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

import com.college.registration.entity.Announcement;
import com.college.registration.service.AnnouncementService;
import com.college.registration.util.BusinessException;
import com.college.registration.util.DateUtil;
import com.college.registration.util.FormMaps;
import com.college.registration.util.WebUtil;

@Controller
@RequestMapping("/admin/announcements")
public class AdminAnnouncementController extends BaseController {

    @Autowired
    private AnnouncementService announcementService;

    @GetMapping
    public String list(Model model) {
        model.addAttribute("announcements", announcementService.all());
        model.addAttribute("today", DateUtil.today());
        return "admin/announcements";
    }

    @GetMapping("/new")
    public String newForm(Model model) {
        Map<String, String> defaults = new LinkedHashMap<String, String>();
        defaults.put("publishDate", FormMaps.date(DateUtil.today()));
        defaults.put("published", "on");
        formModel(model, null, defaults, new LinkedHashMap<String, String>());
        return "admin/announcement-form";
    }

    @PostMapping("/new")
    public String create(HttpServletRequest request, Model model, RedirectAttributes redirect) {
        Map<String, String> form = WebUtil.formMap(request);
        Map<String, String> errors = announcementService.validate(form);
        if (errors.isEmpty()) {
            announcementService.create(form);
            redirect.addFlashAttribute("success", "Announcement created.");
            return "redirect:/admin/announcements";
        }
        formModel(model, null, form, errors);
        return "admin/announcement-form";
    }

    @GetMapping("/{id}/edit")
    public String editForm(@PathVariable("id") Long id, Model model, RedirectAttributes redirect) {
        Announcement a = announcementService.get(id);
        if (a == null) {
            redirect.addFlashAttribute("error", "Announcement not found.");
            return "redirect:/admin/announcements";
        }
        formModel(model, a, FormMaps.announcement(a), new LinkedHashMap<String, String>());
        return "admin/announcement-form";
    }

    @PostMapping("/{id}/edit")
    public String edit(@PathVariable("id") Long id, HttpServletRequest request, Model model,
                       RedirectAttributes redirect) {
        Announcement a = announcementService.get(id);
        if (a == null) {
            redirect.addFlashAttribute("error", "Announcement not found.");
            return "redirect:/admin/announcements";
        }
        Map<String, String> form = WebUtil.formMap(request);
        Map<String, String> errors = announcementService.validate(form);
        if (errors.isEmpty()) {
            try {
                announcementService.update(id, form);
                redirect.addFlashAttribute("success", "Announcement updated.");
                return "redirect:/admin/announcements";
            } catch (BusinessException ex) {
                errors.put("global", ex.getMessage());
            }
        }
        formModel(model, a, form, errors);
        return "admin/announcement-form";
    }

    @PostMapping("/{id}/publish")
    public String publish(@PathVariable("id") Long id, @RequestParam("published") boolean published,
                          RedirectAttributes redirect) {
        try {
            announcementService.setPublished(id, published);
            redirect.addFlashAttribute("success", published ? "Announcement published." : "Announcement unpublished.");
        } catch (BusinessException ex) {
            redirect.addFlashAttribute("error", ex.getMessage());
        }
        return "redirect:/admin/announcements";
    }

    private void formModel(Model model, Announcement a, Map<String, String> form, Map<String, String> errors) {
        model.addAttribute("announcement", a);
        model.addAttribute("form", form);
        model.addAttribute("errors", errors);
    }
}
