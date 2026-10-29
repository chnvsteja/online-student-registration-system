package com.college.registration.controller;

import java.util.LinkedHashMap;
import java.util.Map;

import javax.servlet.http.HttpSession;

import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.core.env.Environment;
import org.springframework.stereotype.Controller;
import org.springframework.ui.Model;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.PathVariable;
import org.springframework.web.bind.annotation.PostMapping;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RequestParam;
import org.springframework.web.servlet.mvc.support.RedirectAttributes;

import com.college.registration.dao.EnrollmentFilter;
import com.college.registration.entity.Enrollment;
import com.college.registration.entity.EnrollmentStatus;
import com.college.registration.service.DepartmentService;
import com.college.registration.service.EnrollmentService;
import com.college.registration.util.BusinessException;
import com.college.registration.util.PageResult;
import com.college.registration.util.ValidationUtil;
import com.college.registration.util.WebUtil;

@Controller
@RequestMapping("/admin/enrollments")
public class AdminEnrollmentController extends BaseController {

    @Autowired
    private EnrollmentService enrollmentService;
    @Autowired
    private DepartmentService departmentService;
    @Autowired
    private Environment env;

    @GetMapping
    public String list(@RequestParam(value = "student", required = false) String student,
                       @RequestParam(value = "course", required = false) String course,
                       @RequestParam(value = "departmentId", required = false) Long departmentId,
                       @RequestParam(value = "semester", required = false) Integer semester,
                       @RequestParam(value = "status", required = false) String status,
                       @RequestParam(value = "page", defaultValue = "1") int page,
                       Model model) {
        EnrollmentFilter f = new EnrollmentFilter();
        f.setStudent(student);
        f.setCourse(course);
        f.setDepartmentId(departmentId);
        f.setSemester(semester);
        f.setStatus(EnrollmentStatus.fromParam(status));
        int size = ValidationUtil.toInt(env.getProperty("app.pageSize", "10"), 10);
        PageResult<Enrollment> result = enrollmentService.search(f, page, size);

        Map<String, String> qs = new LinkedHashMap<String, String>();
        qs.put("student", student);
        qs.put("course", course);
        qs.put("departmentId", departmentId == null ? null : String.valueOf(departmentId));
        qs.put("semester", semester == null ? null : String.valueOf(semester));
        qs.put("status", status);
        model.addAttribute("result", result);
        model.addAttribute("departments", departmentService.all());
        model.addAttribute("statuses", EnrollmentStatus.values());
        model.addAttribute("student", student);
        model.addAttribute("course", course);
        model.addAttribute("departmentId", departmentId);
        model.addAttribute("semester", semester);
        model.addAttribute("status", status);
        model.addAttribute("qs", WebUtil.queryString(qs));
        return "admin/enrollments";
    }

    @GetMapping("/{id}")
    public String detail(@PathVariable("id") Long id, Model model, RedirectAttributes redirect) {
        Enrollment e = enrollmentService.detail(id);
        if (e == null) {
            redirect.addFlashAttribute("error", "Enrollment request not found.");
            return "redirect:/admin/enrollments";
        }
        model.addAttribute("enrollment", e);
        return "admin/enrollment-detail";
    }

    @PostMapping("/{id}/approve")
    public String approve(@PathVariable("id") Long id, HttpSession session, RedirectAttributes redirect,
                          @RequestParam(value = "remarks", required = false) String remarks) {
        try {
            enrollmentService.approve(id, userId(session), remarks);
            redirect.addFlashAttribute("success", "Enrollment approved and the seat has been reserved.");
        } catch (BusinessException ex) {
            redirect.addFlashAttribute("error", ex.getMessage());
        }
        return "redirect:/admin/enrollments/" + id;
    }

    @PostMapping("/{id}/reject")
    public String reject(@PathVariable("id") Long id, HttpSession session, RedirectAttributes redirect,
                         @RequestParam(value = "remarks", required = false) String remarks) {
        try {
            enrollmentService.reject(id, userId(session), remarks);
            redirect.addFlashAttribute("success", "Enrollment request rejected.");
        } catch (BusinessException ex) {
            redirect.addFlashAttribute("error", ex.getMessage());
        }
        return "redirect:/admin/enrollments/" + id;
    }
}
