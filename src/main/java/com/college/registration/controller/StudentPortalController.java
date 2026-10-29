package com.college.registration.controller;

import java.util.ArrayList;
import java.util.LinkedHashMap;
import java.util.List;
import java.util.Map;

import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpSession;

import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Controller;
import org.springframework.ui.Model;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.PostMapping;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RequestParam;
import org.springframework.web.servlet.mvc.support.RedirectAttributes;

import com.college.registration.entity.Enrollment;
import com.college.registration.entity.EnrollmentStatus;
import com.college.registration.entity.Student;
import com.college.registration.service.AnnouncementService;
import com.college.registration.service.CourseService;
import com.college.registration.service.CourseView;
import com.college.registration.service.EnrollmentService;
import com.college.registration.service.StudentService;
import com.college.registration.util.BusinessException;
import com.college.registration.util.FormMaps;
import com.college.registration.util.WebUtil;

/** Everything under /student/** (access is enforced by SecurityInterceptor). */
@Controller
@RequestMapping("/student")
public class StudentPortalController extends BaseController {

    @Autowired
    private StudentService studentService;
    @Autowired
    private CourseService courseService;
    @Autowired
    private EnrollmentService enrollmentService;
    @Autowired
    private AnnouncementService announcementService;

    // ------------------------------------------------------------------ dashboard

    @GetMapping("/dashboard")
    public String dashboard(HttpSession session, Model model) {
        Long id = userId(session);
        Student student = studentService.get(id);
        List<Enrollment> all = enrollmentService.forStudent(id);
        List<Enrollment> approved = new ArrayList<Enrollment>();
        int pending = 0;
        for (Enrollment e : all) {
            if (e.getStatus() == EnrollmentStatus.APPROVED) {
                approved.add(e);
            } else if (e.getStatus() == EnrollmentStatus.PENDING) {
                pending++;
            }
        }
        List<CourseView> eligible = new ArrayList<CourseView>();
        for (CourseView v : courseService.coursesForStudent(id)) {
            if (v.isEligible() && eligible.size() < 5) {
                eligible.add(v);
            }
        }
        model.addAttribute("student", student);
        model.addAttribute("approved", approved);
        model.addAttribute("pendingCount", pending);
        model.addAttribute("eligibleCourses", eligible);
        model.addAttribute("announcements", announcementService.active());
        model.addAttribute("notifications", enrollmentService.recentDecisions(id, 5));
        return "student/dashboard";
    }

    // ------------------------------------------------------------------ profile

    @GetMapping("/profile")
    public String profile(HttpSession session, Model model) {
        Student s = studentService.get(userId(session));
        profileModel(model, s, FormMaps.student(s), new LinkedHashMap<String, String>(),
                new LinkedHashMap<String, String>());
        return "student/profile";
    }

    @PostMapping("/profile")
    public String updateProfile(HttpServletRequest request, HttpSession session, Model model,
                                RedirectAttributes redirect) {
        Long id = userId(session);
        Map<String, String> form = WebUtil.formMap(request);
        Map<String, String> errors = studentService.updateOwnProfile(id, form);
        if (errors.isEmpty()) {
            redirect.addFlashAttribute("success", "Your profile has been updated.");
            return "redirect:/student/profile";
        }
        profileModel(model, studentService.get(id), form, errors, new LinkedHashMap<String, String>());
        return "student/profile";
    }

    @PostMapping("/profile/password")
    public String changePassword(HttpSession session, Model model, RedirectAttributes redirect,
                                 @RequestParam(value = "currentPassword", defaultValue = "") String current,
                                 @RequestParam(value = "newPassword", defaultValue = "") String newPassword,
                                 @RequestParam(value = "confirmPassword", defaultValue = "") String confirm) {
        Long id = userId(session);
        Map<String, String> errors = studentService.changePassword(id, current, newPassword, confirm);
        if (errors.isEmpty()) {
            redirect.addFlashAttribute("success", "Your password has been changed.");
            return "redirect:/student/profile";
        }
        Student s = studentService.get(id);
        profileModel(model, s, FormMaps.student(s), new LinkedHashMap<String, String>(), errors);
        return "student/profile";
    }

    private void profileModel(Model model, Student student, Map<String, String> form,
                              Map<String, String> errors, Map<String, String> pwErrors) {
        model.addAttribute("student", student);
        model.addAttribute("form", form);
        model.addAttribute("errors", errors);
        model.addAttribute("pwErrors", pwErrors);
    }

    // ------------------------------------------------------------------ courses and enrollments

    @GetMapping("/courses")
    public String courses(HttpSession session, Model model) {
        Long id = userId(session);
        model.addAttribute("student", studentService.get(id));
        model.addAttribute("courses", courseService.coursesForStudent(id));
        return "student/courses";
    }

    @PostMapping("/enroll")
    public String enroll(HttpSession session, RedirectAttributes redirect, @RequestParam("courseId") Long courseId) {
        try {
            enrollmentService.enroll(userId(session), courseId);
            redirect.addFlashAttribute("success",
                    "Enrollment request submitted. It will appear as Pending until an administrator approves it.");
            return "redirect:/student/enrollments";
        } catch (BusinessException ex) {
            redirect.addFlashAttribute("error", ex.getMessage());
            return "redirect:/student/courses";
        }
    }

    @GetMapping("/enrollments")
    public String enrollments(HttpSession session, Model model) {
        model.addAttribute("enrollments", enrollmentService.forStudent(userId(session)));
        return "student/enrollments";
    }

    @PostMapping("/enrollments/cancel")
    public String cancel(HttpSession session, RedirectAttributes redirect,
                         @RequestParam("enrollmentId") Long enrollmentId) {
        try {
            enrollmentService.cancel(userId(session), enrollmentId);
            redirect.addFlashAttribute("success", "Your enrollment has been cancelled.");
        } catch (BusinessException ex) {
            redirect.addFlashAttribute("error", ex.getMessage());
        }
        return "redirect:/student/enrollments";
    }

    // ------------------------------------------------------------------ history and announcements

    @GetMapping("/history")
    public String history(HttpSession session, Model model) {
        model.addAttribute("enrollments", enrollmentService.forStudent(userId(session)));
        model.addAttribute("student", studentService.get(userId(session)));
        return "student/history";
    }

    @GetMapping("/announcements")
    public String announcements(Model model) {
        model.addAttribute("announcements", announcementService.active());
        return "student/announcements";
    }
}
