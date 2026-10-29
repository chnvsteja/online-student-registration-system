package com.college.registration.service;

import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import com.college.registration.dao.CourseDao;
import com.college.registration.dao.DepartmentDao;
import com.college.registration.dao.EnrollmentDao;
import com.college.registration.dao.StudentDao;
import com.college.registration.entity.EnrollmentStatus;

@Service
@Transactional(readOnly = true)
public class DashboardService {

    @Autowired
    private StudentDao studentDao;
    @Autowired
    private DepartmentDao departmentDao;
    @Autowired
    private CourseDao courseDao;
    @Autowired
    private EnrollmentDao enrollmentDao;

    public DashboardStats stats() {
        DashboardStats s = new DashboardStats();
        s.setTotalStudents(studentDao.count());
        s.setActiveStudents(studentDao.countActive());
        s.setTotalDepartments(departmentDao.count());
        s.setTotalCourses(courseDao.count());
        s.setPendingEnrollments(enrollmentDao.countByStatus(EnrollmentStatus.PENDING));
        s.setApprovedEnrollments(enrollmentDao.countByStatus(EnrollmentStatus.APPROVED));
        s.setRejectedEnrollments(enrollmentDao.countByStatus(EnrollmentStatus.REJECTED));
        s.setRecentStudents(studentDao.findRecent(5));
        s.setRecentEnrollments(enrollmentDao.findRecent(5));
        return s;
    }
}
