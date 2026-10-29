package com.college.registration.controller;

import java.util.LinkedHashMap;
import java.util.Map;

import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpSession;

import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Controller;
import org.springframework.ui.Model;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.PostMapping;
import org.springframework.web.bind.annotation.RequestParam;
import org.springframework.web.servlet.mvc.support.RedirectAttributes;

import com.college.registration.entity.Admin;
import com.college.registration.entity.Student;
import com.college.registration.service.AdminService;
import com.college.registration.service.DepartmentService;
import com.college.registration.service.StudentService;
import com.college.registration.util.BusinessException;
import com.college.registration.util.Constants;
import com.college.registration.util.SessionUser;
import com.college.registration.util.WebUtil;

/** Registration, login and logout for both roles. */
@Controller
public class AuthController extends BaseController {

    @Autowired
    private StudentService studentService;
    @Autowired
    private AdminService adminService;
    @Autowired
    private DepartmentService departmentService;

    // ------------------------------------------------------------------ student registration

    @GetMapping("/register")
    public String registerForm(HttpSession session, Model model) {
        if (user(session) != null && user(session).isStudent()) {
            return "redirect:/student/dashboard";
        }
        prepareRegistration(model, new LinkedHashMap<String, String>(), new LinkedHashMap<String, String>());
        return "public/register";
    }

    @PostMapping("/register")
    public String register(HttpServletRequest request,
                           @RequestParam(value = "password", required = false) String password,
                           @RequestParam(value = "confirmPassword", required = false) String confirmPassword,
                           Model model, RedirectAttributes redirect) {
        Map<String, String> form = WebUtil.formMap(request);
        Map<String, String> errors = studentService.validateRegistration(form, password, confirmPassword);
        if (errors.isEmpty()) {
            try {
                Student student = studentService.register(form, password);
                redirect.addFlashAttribute("success", "Registration successful! Your registration number is "
                        + student.getRegistrationNumber() + ". You can now log in with your email address.");
                return "redirect:/login";
            } catch (BusinessException ex) {
                errors.put("global", ex.getMessage());
            }
        }
        prepareRegistration(model, form, errors);
        return "public/register";
    }

    private void prepareRegistration(Model model, Map<String, String> form, Map<String, String> errors) {
        model.addAttribute("departments", departmentService.active());
        model.addAttribute("form", form);
        model.addAttribute("errors", errors);
    }

    // ------------------------------------------------------------------ student login

    @GetMapping("/login")
    public String loginForm(HttpSession session) {
        if (user(session) != null && user(session).isStudent()) {
            return "redirect:/student/dashboard";
        }
        return "public/login";
    }

    @PostMapping("/login")
    public String login(HttpServletRequest request,
                        @RequestParam(value = "identifier", required = false, defaultValue = "") String identifier,
                        @RequestParam(value = "password", required = false, defaultValue = "") String password,
                        Model model) {
        try {
            Student s = studentService.authenticate(identifier, password, request.getRemoteAddr());
            startSession(request, new SessionUser(s.getId(), Constants.ROLE_STUDENT, s.getFullName(),
                    s.getRegistrationNumber()));
            return "redirect:/student/dashboard";
        } catch (BusinessException ex) {
            model.addAttribute("error", ex.getMessage());
            model.addAttribute("identifier", identifier.trim());
            return "public/login";
        }
    }

    // ------------------------------------------------------------------ administrator login

    @GetMapping("/admin/login")
    public String adminLoginForm(HttpSession session) {
        if (user(session) != null && user(session).isAdmin()) {
            return "redirect:/admin/dashboard";
        }
        return "public/admin-login";
    }

    @PostMapping("/admin/login")
    public String adminLogin(HttpServletRequest request,
                             @RequestParam(value = "username", required = false, defaultValue = "") String username,
                             @RequestParam(value = "password", required = false, defaultValue = "") String password,
                             Model model) {
        try {
            Admin a = adminService.authenticate(username, password, request.getRemoteAddr());
            startSession(request, new SessionUser(a.getId(), Constants.ROLE_ADMIN, a.getFullName(), a.getUsername()));
            return "redirect:/admin/dashboard";
        } catch (BusinessException ex) {
            model.addAttribute("error", ex.getMessage());
            model.addAttribute("username", username.trim());
            return "public/admin-login";
        }
    }

    // ------------------------------------------------------------------ logout

    @PostMapping("/logout")
    public String logout(HttpSession session) {
        SessionUser u = user(session);
        boolean admin = u != null && u.isAdmin();
        session.invalidate();
        return admin ? "redirect:/admin/login?loggedOut=1" : "redirect:/login?loggedOut=1";
    }

    // ------------------------------------------------------------------ helpers

    /** New session id on login (prevents session fixation) and a fresh CSRF token. */
    private void startSession(HttpServletRequest request, SessionUser user) {
        request.getSession(true);
        request.changeSessionId();
        HttpSession session = request.getSession();
        session.removeAttribute(Constants.CSRF_TOKEN);
        session.setAttribute(Constants.SESSION_USER, user);
    }
}
