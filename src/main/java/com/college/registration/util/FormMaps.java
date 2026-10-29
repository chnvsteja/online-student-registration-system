package com.college.registration.util;

import java.text.SimpleDateFormat;
import java.util.Date;
import java.util.LinkedHashMap;
import java.util.Map;

import com.college.registration.entity.Announcement;
import com.college.registration.entity.Course;
import com.college.registration.entity.Department;
import com.college.registration.entity.Student;

/** Converts entities into the String maps the JSP forms are bound to when editing. */
public final class FormMaps {

    private FormMaps() {
    }

    public static String date(Date d) {
        return d == null ? "" : new SimpleDateFormat("yyyy-MM-dd").format(d);
    }

    private static String s(Object o) {
        return o == null ? "" : String.valueOf(o);
    }

    public static Map<String, String> student(Student st) {
        Map<String, String> f = new LinkedHashMap<String, String>();
        f.put("firstName", st.getFirstName());
        f.put("lastName", st.getLastName());
        f.put("email", st.getEmail());
        f.put("phone", st.getPhone());
        f.put("gender", st.getGender());
        f.put("dateOfBirth", date(st.getDateOfBirth()));
        f.put("address", st.getAddress());
        f.put("departmentId", s(st.getDepartment().getId()));
        f.put("program", st.getProgram());
        f.put("currentSemester", s(st.getCurrentSemester()));
        f.put("academicYear", st.getAcademicYear());
        return f;
    }

    public static Map<String, String> department(Department d) {
        Map<String, String> f = new LinkedHashMap<String, String>();
        f.put("code", d.getCode());
        f.put("name", d.getName());
        f.put("description", s(d.getDescription()));
        return f;
    }

    public static Map<String, String> course(Course c) {
        Map<String, String> f = new LinkedHashMap<String, String>();
        f.put("code", c.getCode());
        f.put("title", c.getTitle());
        f.put("description", s(c.getDescription()));
        f.put("departmentId", s(c.getDepartment().getId()));
        f.put("credits", s(c.getCredits()));
        f.put("semester", s(c.getSemester()));
        f.put("academicYear", c.getAcademicYear());
        f.put("capacity", s(c.getCapacity()));
        f.put("enrollmentDeadline", date(c.getEnrollmentDeadline()));
        return f;
    }

    public static Map<String, String> announcement(Announcement a) {
        Map<String, String> f = new LinkedHashMap<String, String>();
        f.put("title", a.getTitle());
        f.put("message", a.getMessage());
        f.put("publishDate", date(a.getPublishDate()));
        f.put("expiryDate", date(a.getExpiryDate()));
        f.put("published", a.isPublished() ? "on" : "");
        return f;
    }
}
