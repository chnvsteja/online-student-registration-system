package com.college.registration.controller;

import java.util.LinkedHashMap;
import java.util.Map;

import javax.servlet.http.HttpServletRequest;

import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Controller;
import org.springframework.ui.Model;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.PathVariable;
import org.springframework.web.bind.annotation.PostMapping;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RequestParam;
import org.springframework.web.servlet.mvc.support.RedirectAttributes;

import com.college.registration.entity.Course;
import com.college.registration.service.CourseService;
import com.college.registration.service.DepartmentService;
import com.college.registration.service.EnrollmentService;
import com.college.registration.util.BusinessException;
import com.college.registration.util.DateUtil;
import com.college.registration.util.FormMaps;
import com.college.registration.util.WebUtil;

@Controller
@RequestMapping("/admin/courses")
public class AdminCourseController extends BaseController {

    @Autowired
    private CourseService courseService;
    @Autowired
    private DepartmentService departmentService;
    @Autowired
    private EnrollmentService enrollmentService;

    @GetMapping
    public String list(Model model) {
        model.addAttribute("courses", courseService.all());
        return "admin/courses";
    }

    @GetMapping("/new")
    public String newForm(Model model) {
        Map<String, String> defaults = new LinkedHashMap<String, String>();
        defaults.put("credits", "3");
        defaults.put("semester", "1");
        defaults.put("capacity", "60");
        defaults.put("academicYear", DateUtil.currentAcademicYear());
        formModel(model, null, defaults, new LinkedHashMap<String, String>());
        return "admin/course-form";
    }

    @PostMapping("/new")
    public String create(HttpServletRequest request, Model model, RedirectAttributes redirect) {
        Map<String, String> form = WebUtil.formMap(request);
        Map<String, String> errors = courseService.validate(form, null);
        if (errors.isEmpty()) {
            try {
                Course c = courseService.create(form);
                redirect.addFlashAttribute("success", "Course " + c.getCode() + " created.");
                return "redirect:/admin/courses";
            } catch (BusinessException ex) {
                errors.put("global", ex.getMessage());
            }
        }
        formModel(model, null, form, errors);
        return "admin/course-form";
    }

    @GetMapping("/{id}")
    public String detail(@PathVariable("id") Long id, Model model, RedirectAttributes redirect) {
        Course c = courseService.get(id);
        if (c == null) {
            redirect.addFlashAttribute("error", "Course not found.");
            return "redirect:/admin/courses";
        }
        model.addAttribute("course", c);
        model.addAttribute("enrollments", enrollmentService.forCourse(id));
        return "admin/course-detail";
    }

    @GetMapping("/{id}/edit")
    public String editForm(@PathVariable("id") Long id, Model model, RedirectAttributes redirect) {
        Course c = courseService.get(id);
        if (c == null) {
            redirect.addFlashAttribute("error", "Course not found.");
            return "redirect:/admin/courses";
        }
        formModel(model, c, FormMaps.course(c), new LinkedHashMap<String, String>());
        return "admin/course-form";
    }

    @PostMapping("/{id}/edit")
    public String edit(@PathVariable("id") Long id, HttpServletRequest request, Model model,
                       RedirectAttributes redirect) {
        Course c = courseService.get(id);
        if (c == null) {
            redirect.addFlashAttribute("error", "Course not found.");
            return "redirect:/admin/courses";
        }
        Map<String, String> form = WebUtil.formMap(request);
        Map<String, String> errors = courseService.validate(form, id);
        if (errors.isEmpty()) {
            try {
                courseService.update(id, form);
                redirect.addFlashAttribute("success", "Course updated.");
                return "redirect:/admin/courses";
            } catch (BusinessException ex) {
                errors.put("global", ex.getMessage());
            }
        }
        formModel(model, c, form, errors);
        return "admin/course-form";
    }

    @PostMapping("/{id}/status")
    public String setStatus(@PathVariable("id") Long id, @RequestParam("active") boolean active,
                            RedirectAttributes redirect) {
        try {
            courseService.setActive(id, active);
            redirect.addFlashAttribute("success", active ? "Course activated." : "Course deactivated.");
        } catch (BusinessException ex) {
            redirect.addFlashAttribute("error", ex.getMessage());
        }
        return "redirect:/admin/courses";
    }

    private void formModel(Model model, Course c, Map<String, String> form, Map<String, String> errors) {
        model.addAttribute("course", c);
        model.addAttribute("form", form);
        model.addAttribute("errors", errors);
        model.addAttribute("departments", departmentService.all());
    }
}
