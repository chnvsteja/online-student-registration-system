package com.college.registration.interceptor;

import java.nio.charset.StandardCharsets;
import java.security.MessageDigest;
import java.security.SecureRandom;
import java.util.Base64;

import javax.servlet.DispatcherType;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;
import javax.servlet.http.HttpSession;

import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.core.env.Environment;
import org.springframework.stereotype.Component;
import org.springframework.web.servlet.HandlerInterceptor;
import org.springframework.web.util.UrlPathHelper;

import com.college.registration.service.AdminService;
import com.college.registration.service.StudentService;
import com.college.registration.util.Constants;
import com.college.registration.util.SessionUser;

/**
 * Single gatekeeper for every request handled by Spring MVC. It is the server-side enforcement point for:
 * <ul>
 *   <li>authentication and role checks on /student/** and /admin/** (hiding links is never relied upon),</li>
 *   <li>re-checking on each request that the account is still active,</li>
 *   <li>CSRF protection (synchroniser token) for every state-changing request,</li>
 *   <li>publishing branding/context values to the JSP views.</li>
 * </ul>
 */
@Component
public class SecurityInterceptor implements HandlerInterceptor {

    private final UrlPathHelper pathHelper = new UrlPathHelper();
    private final SecureRandom random = new SecureRandom();

    @Autowired
    private Environment env;
    @Autowired
    private StudentService studentService;
    @Autowired
    private AdminService adminService;

    @Override
    public boolean preHandle(HttpServletRequest request, HttpServletResponse response, Object handler)
            throws Exception {
        publishViewAttributes(request);

        String path = pathHelper.getPathWithinApplication(request);
        boolean errorDispatch = request.getDispatcherType() == DispatcherType.ERROR || path.startsWith("/error/");
        if (errorDispatch) {
            HttpSession existing = request.getSession(false);
            if (existing != null && existing.getAttribute(Constants.CSRF_TOKEN) != null) {
                request.setAttribute(Constants.CSRF_TOKEN, existing.getAttribute(Constants.CSRF_TOKEN));
            }
            return true;
        }

        HttpSession session = request.getSession(true);
        String token = (String) session.getAttribute(Constants.CSRF_TOKEN);
        if (token == null) {
            token = newToken();
            session.setAttribute(Constants.CSRF_TOKEN, token);
        }
        request.setAttribute(Constants.CSRF_TOKEN, token);

        if (!isSafeMethod(request.getMethod()) && !validToken(token, request.getParameter("_csrf"))) {
            response.sendError(HttpServletResponse.SC_FORBIDDEN);
            return false;
        }

        SessionUser user = (SessionUser) session.getAttribute(Constants.SESSION_USER);
        String ctx = request.getContextPath();

        if (isAdminArea(path) && !"/admin/login".equals(path)) {
            if (user == null) {
                response.sendRedirect(ctx + "/admin/login");
                return false;
            }
            if (!user.isAdmin()) {
                response.sendError(HttpServletResponse.SC_FORBIDDEN);
                return false;
            }
            if (!adminService.isActive(user.getId())) {
                session.invalidate();
                response.sendRedirect(ctx + "/admin/login?reason=deactivated");
                return false;
            }
        } else if (isStudentArea(path)) {
            if (user == null) {
                response.sendRedirect(ctx + "/login");
                return false;
            }
            if (!user.isStudent()) {
                response.sendError(HttpServletResponse.SC_FORBIDDEN);
                return false;
            }
            if (!studentService.isActive(user.getId())) {
                session.invalidate();
                response.sendRedirect(ctx + "/login?reason=deactivated");
                return false;
            }
        }
        return true;
    }

    private void publishViewAttributes(HttpServletRequest request) {
        request.setAttribute("ctx", request.getContextPath());
        request.setAttribute("collegeName", env.getProperty("college.name", "College"));
        request.setAttribute("collegeFullName", env.getProperty("college.fullName", "College"));
        request.setAttribute("portalName", env.getProperty("college.portalName", "Student Registration Portal"));
        request.setAttribute("contactEmail", env.getProperty("college.contact.email", ""));
        request.setAttribute("contactPhone", env.getProperty("college.contact.phone", ""));
        request.setAttribute("contactAddress", env.getProperty("college.contact.address", ""));
    }

    private boolean isAdminArea(String path) {
        return path.equals("/admin") || path.startsWith("/admin/");
    }

    private boolean isStudentArea(String path) {
        return path.equals("/student") || path.startsWith("/student/");
    }

    private boolean isSafeMethod(String method) {
        return "GET".equals(method) || "HEAD".equals(method) || "OPTIONS".equals(method) || "TRACE".equals(method);
    }

    private boolean validToken(String expected, String sent) {
        return sent != null && MessageDigest.isEqual(expected.getBytes(StandardCharsets.UTF_8),
                sent.getBytes(StandardCharsets.UTF_8));
    }

    private String newToken() {
        byte[] bytes = new byte[32];
        random.nextBytes(bytes);
        return Base64.getUrlEncoder().withoutPadding().encodeToString(bytes);
    }
}
