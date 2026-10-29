package com.college.registration.controller;

import java.io.IOException;
import java.io.PrintWriter;
import java.util.LinkedHashMap;
import java.util.List;
import java.util.Map;

import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;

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

import com.college.registration.dao.StudentFilter;
import com.college.registration.entity.Student;
import com.college.registration.service.DepartmentService;
import com.college.registration.service.EnrollmentService;
import com.college.registration.service.StudentService;
import com.college.registration.util.BusinessException;
import com.college.registration.util.DateUtil;
import com.college.registration.util.FormMaps;
import com.college.registration.util.PageResult;
import com.college.registration.util.ValidationUtil;
import com.college.registration.util.WebUtil;

/** Student management for administrators (access is enforced by SecurityInterceptor). */
@Controller
@RequestMapping("/admin/students")
public class AdminStudentController extends BaseController {

    @Autowired
    private StudentService studentService;
    @Autowired
    private DepartmentService departmentService;
    @Autowired
    private EnrollmentService enrollmentService;
    @Autowired
    private Environment env;

    private StudentFilter filter(String q, Long departmentId, String program, String status) {
        StudentFilter f = new StudentFilter();
        f.setQ(q);
        f.setDepartmentId(departmentId);
        f.setProgram(program);
        if ("ACTIVE".equals(status)) {
            f.setActive(Boolean.TRUE);
        } else if ("INACTIVE".equals(status)) {
            f.setActive(Boolean.FALSE);
        }
        return f;
    }

    @GetMapping
    public String list(@RequestParam(value = "q", required = false) String q,
                       @RequestParam(value = "departmentId", required = false) Long departmentId,
                       @RequestParam(value = "program", required = false) String program,
                       @RequestParam(value = "status", required = false) String status,
                       @RequestParam(value = "page", defaultValue = "1") int page,
                       Model model) {
        int size = ValidationUtil.toInt(env.getProperty("app.pageSize", "10"), 10);
        PageResult<Student> result = studentService.search(filter(q, departmentId, program, status), page, size);
        Map<String, String> qs = new LinkedHashMap<String, String>();
        qs.put("q", q);
        qs.put("departmentId", departmentId == null ? null : String.valueOf(departmentId));
        qs.put("program", program);
        qs.put("status", status);
        model.addAttribute("result", result);
        model.addAttribute("departments", departmentService.all());
        model.addAttribute("q", q);
        model.addAttribute("departmentId", departmentId);
        model.addAttribute("program", program);
        model.addAttribute("status", status);
        model.addAttribute("qs", WebUtil.queryString(qs));
        return "admin/students";
    }

    @GetMapping("/export")
    public void export(@RequestParam(value = "q", required = false) String q,
                       @RequestParam(value = "departmentId", required = false) Long departmentId,
                       @RequestParam(value = "program", required = false) String program,
                       @RequestParam(value = "status", required = false) String status,
                       HttpServletResponse response) throws IOException {
        List<Student> students = studentService.listForExport(filter(q, departmentId, program, status));
        response.setContentType("text/csv; charset=UTF-8");
        response.setHeader("Content-Disposition", "attachment; filename=\"students.csv\"");
        PrintWriter w = response.getWriter();
        w.write('﻿');          // byte-order mark so Excel reads UTF-8 correctly
        w.write(row("Registration Number", "First Name", "Last Name", "Email", "Phone", "Gender", "Date of Birth",
                "Department", "Program", "Semester", "Academic Year", "Status", "Registered On"));
        for (Student s : students) {                      // password hashes are never exported
            w.write(row(s.getRegistrationNumber(), s.getFirstName(), s.getLastName(), s.getEmail(), s.getPhone(),
                    s.getGender(), FormMaps.date(s.getDateOfBirth()), s.getDepartment().getName(), s.getProgram(),
                    String.valueOf(s.getCurrentSemester()), s.getAcademicYear(), s.isActive() ? "Active" : "Inactive",
                    FormMaps.date(s.getCreatedAt())));
        }
        w.flush();
    }

    private String row(String... cells) {
        StringBuilder sb = new StringBuilder();
        for (int i = 0; i < cells.length; i++) {
            if (i > 0) {
                sb.append(',');
            }
            sb.append(WebUtil.csvCell(cells[i]));
        }
        return sb.append("\r\n").toString();
    }

    @GetMapping("/{id}")
    public String detail(@PathVariable("id") Long id, Model model, RedirectAttributes redirect) {
        Student s = studentService.get(id);
        if (s == null) {
            redirect.addFlashAttribute("error", "Student not found.");
            return "redirect:/admin/students";
        }
        model.addAttribute("student", s);
        model.addAttribute("enrollments", enrollmentService.forStudent(id));
        return "admin/student-detail";
    }

    @GetMapping("/{id}/edit")
    public String editForm(@PathVariable("id") Long id, Model model, RedirectAttributes redirect) {
        Student s = studentService.get(id);
        if (s == null) {
            redirect.addFlashAttribute("error", "Student not found.");
            return "redirect:/admin/students";
        }
        editModel(model, s, FormMaps.student(s), new LinkedHashMap<String, String>());
        return "admin/student-form";
    }

    @PostMapping("/{id}/edit")
    public String edit(@PathVariable("id") Long id, HttpServletRequest request, Model model,
                       RedirectAttributes redirect) {
        Student s = studentService.get(id);
        if (s == null) {
            redirect.addFlashAttribute("error", "Student not found.");
            return "redirect:/admin/students";
        }
        Map<String, String> form = WebUtil.formMap(request);
        Map<String, String> errors = studentService.validateAdminEdit(id, form);
        if (errors.isEmpty()) {
            try {
                studentService.adminUpdate(id, form);
                redirect.addFlashAttribute("success", "Student details updated.");
                return "redirect:/admin/students/" + id;
            } catch (BusinessException ex) {
                errors.put("global", ex.getMessage());
            }
        }
        editModel(model, s, form, errors);
        return "admin/student-form";
    }

    private void editModel(Model model, Student s, Map<String, String> form, Map<String, String> errors) {
        model.addAttribute("student", s);
        model.addAttribute("form", form);
        model.addAttribute("errors", errors);
        model.addAttribute("departments", departmentService.all());
    }

    @PostMapping("/{id}/status")
    public String setStatus(@PathVariable("id") Long id, @RequestParam("active") boolean active,
                            @RequestParam(value = "back", required = false) String back,
                            RedirectAttributes redirect) {
        try {
            studentService.setActive(id, active);
            redirect.addFlashAttribute("success", active ? "Student account activated." : "Student account deactivated.");
        } catch (BusinessException ex) {
            redirect.addFlashAttribute("error", ex.getMessage());
        }
        return "list".equals(back) ? "redirect:/admin/students" : "redirect:/admin/students/" + id;
    }

    @PostMapping("/{id}/password")
    public String resetPassword(@PathVariable("id") Long id,
                                @RequestParam(value = "newPassword", defaultValue = "") String newPassword,
                                RedirectAttributes redirect) {
        try {
            studentService.adminResetPassword(id, newPassword);
            redirect.addFlashAttribute("success", "The student's password has been reset.");
        } catch (BusinessException ex) {
            redirect.addFlashAttribute("error", ex.getMessage());
        }
        return "redirect:/admin/students/" + id;
    }
}
