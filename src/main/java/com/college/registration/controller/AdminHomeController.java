package com.college.registration.controller;

import java.util.LinkedHashMap;
import java.util.Map;

import javax.servlet.http.HttpSession;

import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Controller;
import org.springframework.ui.Model;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.PostMapping;
import org.springframework.web.bind.annotation.RequestParam;
import org.springframework.web.servlet.mvc.support.RedirectAttributes;

import com.college.registration.service.AdminService;
import com.college.registration.service.DashboardService;

/** Administrator dashboard and own-password change. */
@Controller
public class AdminHomeController extends BaseController {

    @Autowired
    private DashboardService dashboardService;
    @Autowired
    private AdminService adminService;

    @GetMapping("/admin/dashboard")
    public String dashboard(Model model) {
        model.addAttribute("stats", dashboardService.stats());
        return "admin/dashboard";
    }

    @GetMapping("/admin/password")
    public String passwordForm(Model model) {
        model.addAttribute("errors", new LinkedHashMap<String, String>());
        return "admin/password";
    }

    @PostMapping("/admin/password")
    public String changePassword(HttpSession session, Model model, RedirectAttributes redirect,
                                 @RequestParam(value = "currentPassword", defaultValue = "") String current,
                                 @RequestParam(value = "newPassword", defaultValue = "") String newPassword,
                                 @RequestParam(value = "confirmPassword", defaultValue = "") String confirm) {
        Map<String, String> errors = adminService.changePassword(userId(session), current, newPassword, confirm);
        if (errors.isEmpty()) {
            redirect.addFlashAttribute("success", "Your password has been changed.");
            return "redirect:/admin/dashboard";
        }
        model.addAttribute("errors", errors);
        return "admin/password";
    }
}
