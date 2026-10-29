package com.college.registration.service;

import com.college.registration.entity.Course;
import com.college.registration.entity.EnrollmentStatus;

/** A course as seen by one student: the course plus that student's eligibility and enrollment state. */
public class CourseView {

    private final Course course;
    private EnrollmentStatus enrollmentStatus;
    private boolean eligible;
    private String note;

    public CourseView(Course course) {
        this.course = course;
    }

    public Course getCourse() { return course; }
    public EnrollmentStatus getEnrollmentStatus() { return enrollmentStatus; }
    public void setEnrollmentStatus(EnrollmentStatus enrollmentStatus) { this.enrollmentStatus = enrollmentStatus; }
    public boolean isEligible() { return eligible; }
    public void setEligible(boolean eligible) { this.eligible = eligible; }
    public String getNote() { return note; }
    public void setNote(String note) { this.note = note; }
}
