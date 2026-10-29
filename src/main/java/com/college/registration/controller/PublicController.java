package com.college.registration.controller;

import java.util.List;

import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.http.HttpStatus;
import org.springframework.stereotype.Controller;
import org.springframework.ui.Model;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.ResponseStatus;

import com.college.registration.entity.Announcement;
import com.college.registration.service.AnnouncementService;
import com.college.registration.service.CourseService;
import com.college.registration.service.DepartmentService;

@Controller
public class PublicController extends BaseController {

    @Autowired
    private AnnouncementService announcementService;
    @Autowired
    private CourseService courseService;
    @Autowired
    private DepartmentService departmentService;

    @GetMapping("/")
    public String home(Model model) {
        List<Announcement> announcements = announcementService.active();
        model.addAttribute("announcements", announcements.size() > 3 ? announcements.subList(0, 3) : announcements);
        model.addAttribute("openCourseCount", courseService.openCourses().size());
        model.addAttribute("departmentCount", departmentService.active().size());
        return "public/home";
    }

    @GetMapping("/courses")
    public String courses(Model model) {
        model.addAttribute("courses", courseService.openCourses());
        return "public/courses";
    }

    @GetMapping("/help")
    public String help() {
        return "public/help";
    }

    @RequestMapping("/access-denied")
    @ResponseStatus(HttpStatus.FORBIDDEN)
    public String accessDenied() {
        return "error/access-denied";
    }

    @RequestMapping("/error/404")
    @ResponseStatus(HttpStatus.NOT_FOUND)
    public String notFound() {
        return "error/404";
    }

    @RequestMapping("/error/500")
    @ResponseStatus(HttpStatus.INTERNAL_SERVER_ERROR)
    public String serverError(Model model) {
        model.addAttribute("errorCode", 500);
        model.addAttribute("errorTitle", "Something went wrong");
        model.addAttribute("errorMessage",
                "An unexpected error occurred. Please try again, or contact the administration if it keeps happening.");
        return "error/500";
    }
}
