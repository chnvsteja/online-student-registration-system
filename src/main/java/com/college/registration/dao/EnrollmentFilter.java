package com.college.registration.dao;

import com.college.registration.entity.EnrollmentStatus;

/** Search criteria for the administrator enrollment list. */
public class EnrollmentFilter {

    private String student;
    private String course;
    private Long departmentId;
    private Integer semester;
    private EnrollmentStatus status;

    public String getStudent() { return student; }
    public void setStudent(String student) { this.student = student; }
    public String getCourse() { return course; }
    public void setCourse(String course) { this.course = course; }
    public Long getDepartmentId() { return departmentId; }
    public void setDepartmentId(Long departmentId) { this.departmentId = departmentId; }
    public Integer getSemester() { return semester; }
    public void setSemester(Integer semester) { this.semester = semester; }
    public EnrollmentStatus getStatus() { return status; }
    public void setStatus(EnrollmentStatus status) { this.status = status; }
}
