package com.college.registration.service;

import java.util.LinkedHashMap;
import java.util.Map;

import org.apache.commons.logging.Log;
import org.apache.commons.logging.LogFactory;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.core.env.Environment;
import org.springframework.security.crypto.password.PasswordEncoder;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import com.college.registration.dao.AdminDao;
import com.college.registration.entity.Admin;
import com.college.registration.util.BusinessException;
import com.college.registration.util.ValidationUtil;

@Service
@Transactional
public class AdminService {

    private static final Log LOG = LogFactory.getLog(AdminService.class);

    @Autowired
    private AdminDao adminDao;
    @Autowired
    private PasswordEncoder encoder;
    @Autowired
    private LoginAttemptService attempts;
    @Autowired
    private Environment env;

    private volatile String dummyHash;

    /** A throw-away hash so unknown usernames cost the same time as wrong passwords. */
    private String dummy() {
        if (dummyHash == null) {
            dummyHash = encoder.encode("timing-equaliser-1");
        }
        return dummyHash;
    }

    public Admin authenticate(String username, String password, String clientAddress) {
        String user = username == null ? "" : username.trim();
        String key = "admin:" + clientAddress + ":" + user.toLowerCase();
        attempts.checkAllowed(key);
        Admin admin = user.isEmpty() ? null : adminDao.findByUsername(user);
        boolean matches = encoder.matches(password == null ? "" : password,
                admin != null ? admin.getPasswordHash() : dummy());
        if (admin == null || !matches || !admin.isActive()) {
            attempts.recordFailure(key);
            throw new BusinessException("Invalid username or password.");
        }
        attempts.recordSuccess(key);
        return admin;
    }

    @Transactional(readOnly = true)
    public boolean isActive(Long id) {
        Admin a = adminDao.findById(id);
        return a != null && a.isActive();
    }

    public Map<String, String> changePassword(Long adminId, String current, String newPassword, String confirm) {
        Map<String, String> errors = new LinkedHashMap<String, String>();
        Admin admin = adminDao.findById(adminId);
        if (admin == null) {
            throw new BusinessException("Administrator not found.");
        }
        if (ValidationUtil.isBlank(current) || !encoder.matches(current, admin.getPasswordHash())) {
            errors.put("currentPassword", "Current password is incorrect.");
        }
        if (!ValidationUtil.isStrongPassword(newPassword)) {
            errors.put("newPassword", "New password must be 8-72 characters and include letters and digits.");
        } else if (newPassword.equals(current)) {
            errors.put("newPassword", "New password must be different from the current password.");
        }
        if (newPassword == null || !newPassword.equals(confirm)) {
            errors.put("confirmPassword", "Passwords do not match.");
        }
        if (errors.isEmpty()) {
            admin.setPasswordHash(encoder.encode(newPassword));
        }
        return errors;
    }

    /**
     * Creates the first administrator from application.properties (admin.initial.*) when - and only
     * when - the admins table is empty. Nothing is hard-coded in Java; the password is stored as BCrypt.
     */
    public void createInitialAdminIfNeeded() {
        if (adminDao.count() > 0) {
            return;
        }
        String password = env.getProperty("admin.initial.password", "");
        if (password == null || password.trim().isEmpty()) {
            LOG.warn("No administrator exists and admin.initial.password is empty. Set it in application.properties "
                    + "(or insert an admin row manually, see database/setup.sql) to be able to log in as admin.");
            return;
        }
        if (!ValidationUtil.isStrongPassword(password)) {
            LOG.error("admin.initial.password does not meet the password policy (8-72 chars, letters and digits). "
                    + "No administrator was created.");
            return;
        }
        String username = env.getProperty("admin.initial.username", "admin").trim();
        Admin admin = new Admin();
        admin.setUsername(username);
        admin.setFullName(env.getProperty("admin.initial.fullName", "System Administrator"));
        admin.setEmail(env.getProperty("admin.initial.email", "admin@example.com"));
        admin.setPasswordHash(encoder.encode(password));
        admin.setActive(true);
        adminDao.save(admin);
        LOG.warn("Initial administrator '" + username + "' created. Log in and change the password, then clear "
                + "admin.initial.password in application.properties.");
    }
}
