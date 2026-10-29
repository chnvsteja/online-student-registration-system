package com.college.registration.service;

import java.util.List;

import com.college.registration.entity.Enrollment;
import com.college.registration.entity.Student;

/** Live figures for the administrator dashboard (all read from the database). */
public class DashboardStats {

    private long totalStudents;
    private long activeStudents;
    private long totalDepartments;
    private long totalCourses;
    private long pendingEnrollments;
    private long approvedEnrollments;
    private long rejectedEnrollments;
    private List<Student> recentStudents;
    private List<Enrollment> recentEnrollments;

    public long getTotalStudents() { return totalStudents; }
    public void setTotalStudents(long totalStudents) { this.totalStudents = totalStudents; }
    public long getActiveStudents() { return activeStudents; }
    public void setActiveStudents(long activeStudents) { this.activeStudents = activeStudents; }
    public long getTotalDepartments() { return totalDepartments; }
    public void setTotalDepartments(long totalDepartments) { this.totalDepartments = totalDepartments; }
    public long getTotalCourses() { return totalCourses; }
    public void setTotalCourses(long totalCourses) { this.totalCourses = totalCourses; }
    public long getPendingEnrollments() { return pendingEnrollments; }
    public void setPendingEnrollments(long pendingEnrollments) { this.pendingEnrollments = pendingEnrollments; }
    public long getApprovedEnrollments() { return approvedEnrollments; }
    public void setApprovedEnrollments(long approvedEnrollments) { this.approvedEnrollments = approvedEnrollments; }
    public long getRejectedEnrollments() { return rejectedEnrollments; }
    public void setRejectedEnrollments(long rejectedEnrollments) { this.rejectedEnrollments = rejectedEnrollments; }
    public List<Student> getRecentStudents() { return recentStudents; }
    public void setRecentStudents(List<Student> recentStudents) { this.recentStudents = recentStudents; }
    public List<Enrollment> getRecentEnrollments() { return recentEnrollments; }
    public void setRecentEnrollments(List<Enrollment> recentEnrollments) { this.recentEnrollments = recentEnrollments; }
}
