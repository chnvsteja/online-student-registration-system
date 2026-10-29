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

import com.college.registration.entity.Department;
import com.college.registration.service.CourseService;
import com.college.registration.service.DepartmentService;
import com.college.registration.service.StudentService;
import com.college.registration.util.BusinessException;
import com.college.registration.util.FormMaps;
import com.college.registration.util.WebUtil;

@Controller
@RequestMapping("/admin/departments")
public class AdminDepartmentController extends BaseController {

    @Autowired
    private DepartmentService departmentService;
    @Autowired
    private CourseService courseService;
    @Autowired
    private StudentService studentService;

    @GetMapping
    public String list(Model model) {
        model.addAttribute("departments", departmentService.all());
        return "admin/departments";
    }

    @GetMapping("/new")
    public String newForm(Model model) {
        formModel(model, null, new LinkedHashMap<String, String>(), new LinkedHashMap<String, String>());
        return "admin/department-form";
    }

    @PostMapping("/new")
    public String create(HttpServletRequest request, Model model, RedirectAttributes redirect) {
        Map<String, String> form = WebUtil.formMap(request);
        Map<String, String> errors = departmentService.validate(form, null);
        if (errors.isEmpty()) {
            try {
                Department d = departmentService.create(form);
                redirect.addFlashAttribute("success", "Department " + d.getCode() + " created.");
                return "redirect:/admin/departments";
            } catch (BusinessException ex) {
                errors.put("global", ex.getMessage());
            }
        }
        formModel(model, null, form, errors);
        return "admin/department-form";
    }

    @GetMapping("/{id}")
    public String detail(@PathVariable("id") Long id, Model model, RedirectAttributes redirect) {
        Department d = departmentService.get(id);
        if (d == null) {
            redirect.addFlashAttribute("error", "Department not found.");
            return "redirect:/admin/departments";
        }
        model.addAttribute("department", d);
        model.addAttribute("courses", courseService.byDepartment(id));
        model.addAttribute("students", studentService.byDepartment(id));
        return "admin/department-detail";
    }

    @GetMapping("/{id}/edit")
    public String editForm(@PathVariable("id") Long id, Model model, RedirectAttributes redirect) {
        Department d = departmentService.get(id);
        if (d == null) {
            redirect.addFlashAttribute("error", "Department not found.");
            return "redirect:/admin/departments";
        }
        formModel(model, d, FormMaps.department(d), new LinkedHashMap<String, String>());
        return "admin/department-form";
    }

    @PostMapping("/{id}/edit")
    public String edit(@PathVariable("id") Long id, HttpServletRequest request, Model model,
                       RedirectAttributes redirect) {
        Department d = departmentService.get(id);
        if (d == null) {
            redirect.addFlashAttribute("error", "Department not found.");
            return "redirect:/admin/departments";
        }
        Map<String, String> form = WebUtil.formMap(request);
        Map<String, String> errors = departmentService.validate(form, id);
        if (errors.isEmpty()) {
            try {
                departmentService.update(id, form);
                redirect.addFlashAttribute("success", "Department updated.");
                return "redirect:/admin/departments";
            } catch (BusinessException ex) {
                errors.put("global", ex.getMessage());
            }
        }
        formModel(model, d, form, errors);
        return "admin/department-form";
    }

    @PostMapping("/{id}/status")
    public String setStatus(@PathVariable("id") Long id, @RequestParam("active") boolean active,
                            RedirectAttributes redirect) {
        try {
            departmentService.setActive(id, active);
            redirect.addFlashAttribute("success", active ? "Department activated." : "Department deactivated.");
        } catch (BusinessException ex) {
            redirect.addFlashAttribute("error", ex.getMessage());
        }
        return "redirect:/admin/departments";
    }

    private void formModel(Model model, Department d, Map<String, String> form, Map<String, String> errors) {
        model.addAttribute("department", d);
        model.addAttribute("form", form);
        model.addAttribute("errors", errors);
    }
}
