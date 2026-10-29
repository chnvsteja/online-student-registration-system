package com.college.registration.service;

import java.util.Date;
import java.util.List;

import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import com.college.registration.dao.AdminDao;
import com.college.registration.dao.CourseDao;
import com.college.registration.dao.EnrollmentDao;
import com.college.registration.dao.EnrollmentFilter;
import com.college.registration.dao.StudentDao;
import com.college.registration.entity.Admin;
import com.college.registration.entity.Course;
import com.college.registration.entity.Enrollment;
import com.college.registration.entity.EnrollmentStatus;
import com.college.registration.entity.Student;
import com.college.registration.util.BusinessException;
import com.college.registration.util.DateUtil;
import com.college.registration.util.PageResult;
import com.college.registration.util.ValidationUtil;

/**
 * Enrollment business rules.
 *
 * Concurrency design: every operation that can change seat counts or enrollment status first takes a
 * row lock on the COURSE (SELECT ... FOR UPDATE) before reading anything else that depends on it. All
 * such operations for the same course are therefore serialised by the database, which makes the
 * capacity check, the duplicate check and the "already decided" check race-free. The lock, the status
 * change and the seat update commit or roll back together in one transaction.
 */
@Service
@Transactional
public class EnrollmentService {

    @Autowired
    private EnrollmentDao enrollmentDao;
    @Autowired
    private CourseDao courseDao;
    @Autowired
    private StudentDao studentDao;
    @Autowired
    private AdminDao adminDao;

    // ------------------------------------------------------------------ queries

    @Transactional(readOnly = true)
    public List<Enrollment> forStudent(Long studentId) {
        return enrollmentDao.findByStudent(studentId);
    }

    @Transactional(readOnly = true)
    public List<Enrollment> forCourse(Long courseId) {
        return enrollmentDao.findByCourse(courseId);
    }

    @Transactional(readOnly = true)
    public List<Enrollment> recentDecisions(Long studentId, int n) {
        return enrollmentDao.findRecentDecisions(studentId, n);
    }

    @Transactional(readOnly = true)
    public Enrollment detail(Long id) {
        return enrollmentDao.findDetail(id);
    }

    @Transactional(readOnly = true)
    public PageResult<Enrollment> search(EnrollmentFilter filter, int page, int size) {
        return enrollmentDao.search(filter, page, size);
    }

    // ------------------------------------------------------------------ student actions

    public Enrollment enroll(Long studentId, Long courseId) {
        Course course = courseDao.findByIdForUpdate(courseId);
        if (course == null) {
            throw new BusinessException("Course not found.");
        }
        Student student = studentDao.findById(studentId);
        if (student == null || !student.isActive()) {
            throw new BusinessException("Your account is not active.");
        }
        if (!course.isActive() || !course.getDepartment().isActive()) {
            throw new BusinessException("This course is not open for enrollment.");
        }
        if (DateUtil.isPast(course.getEnrollmentDeadline())) {
            throw new BusinessException("The enrollment deadline for this course has passed.");
        }
        if (course.getSemester() != student.getCurrentSemester()) {
            throw new BusinessException("This course is offered for semester " + course.getSemester()
                    + "; you are registered for semester " + student.getCurrentSemester() + ".");
        }
        if (course.getSeatsAvailable() <= 0) {
            throw new BusinessException("No seats are available in this course.");
        }
        if (enrollmentDao.findLive(studentId, courseId) != null) {
            throw new BusinessException("You have already enrolled in, or requested, this course.");
        }
        Enrollment e = new Enrollment();
        e.setStudent(student);
        e.setCourse(course);
        e.setStatus(EnrollmentStatus.PENDING);
        enrollmentDao.save(e);
        return e;
    }

    /** A student may cancel a pending request, or an approved enrollment until the course deadline. */
    public void cancel(Long studentId, Long enrollmentId) {
        Course course = lockCourseOf(enrollmentId);
        Enrollment e = enrollmentDao.findById(enrollmentId);
        if (course == null || e == null || !e.getStudent().getId().equals(studentId)) {
            throw new BusinessException("Enrollment not found.");
        }
        if (e.getStatus() == EnrollmentStatus.APPROVED) {
            if (DateUtil.isPast(course.getEnrollmentDeadline())) {
                throw new BusinessException("An approved enrollment cannot be cancelled after the enrollment "
                        + "deadline. Please contact the administration office.");
            }
            course.setSeatsTaken(Math.max(0, course.getSeatsTaken() - 1));     // release the seat
        } else if (e.getStatus() != EnrollmentStatus.PENDING) {
            throw new BusinessException("Only pending or approved enrollments can be cancelled.");
        }
        e.setStatus(EnrollmentStatus.CANCELLED);
    }

    // ------------------------------------------------------------------ administrator actions

    public void approve(Long enrollmentId, Long adminId, String remarks) {
        Course course = lockCourseOf(enrollmentId);
        Enrollment e = enrollmentDao.findById(enrollmentId);
        if (course == null || e == null) {
            throw new BusinessException("Enrollment request not found.");
        }
        requirePending(e);
        Student student = e.getStudent();
        if (!student.isActive()) {
            throw new BusinessException("The student's account is deactivated.");
        }
        if (!course.isActive()) {
            throw new BusinessException("The course is deactivated.");
        }
        if (course.getSemester() != student.getCurrentSemester()) {
            throw new BusinessException("The student is in semester " + student.getCurrentSemester()
                    + " but the course is for semester " + course.getSemester() + ".");
        }
        if (course.getSeatsTaken() >= course.getCapacity()) {
            throw new BusinessException("Course capacity has been reached; no seat is left to approve this request.");
        }
        String note = clean(remarks);
        if (note != null && note.length() > 500) {
            throw new BusinessException("Remarks must not exceed 500 characters.");
        }
        course.setSeatsTaken(course.getSeatsTaken() + 1);
        decide(e, EnrollmentStatus.APPROVED, adminId, note);
    }

    public void reject(Long enrollmentId, Long adminId, String remarks) {
        String note = clean(remarks);
        if (note == null || note.length() < 3) {
            throw new BusinessException("Please enter remarks (at least 3 characters) explaining the rejection.");
        }
        if (note.length() > 500) {
            throw new BusinessException("Remarks must not exceed 500 characters.");
        }
        Course course = lockCourseOf(enrollmentId);
        Enrollment e = enrollmentDao.findById(enrollmentId);
        if (course == null || e == null) {
            throw new BusinessException("Enrollment request not found.");
        }
        requirePending(e);
        decide(e, EnrollmentStatus.REJECTED, adminId, note);
    }

    // ------------------------------------------------------------------ helpers

    /**
     * Locks the course row of the given enrollment WITHOUT loading the enrollment first, so that the
     * enrollment and its course are afterwards read fresh, after the lock has been granted.
     */
    private Course lockCourseOf(Long enrollmentId) {
        Long courseId = enrollmentDao.findCourseId(enrollmentId);
        return courseId == null ? null : courseDao.findByIdForUpdate(courseId);
    }

    private void requirePending(Enrollment e) {
        if (e.getStatus() != EnrollmentStatus.PENDING) {
            throw new BusinessException("This request has already been "
                    + e.getStatus().getLabel().toLowerCase() + " and cannot be changed.");
        }
    }

    private void decide(Enrollment e, EnrollmentStatus status, Long adminId, String remarks) {
        Admin admin = adminDao.findById(adminId);
        e.setStatus(status);
        e.setDecidedAt(new Date());
        e.setDecidedBy(admin);
        e.setRemarks(remarks);
    }

    private String clean(String s) {
        return ValidationUtil.isBlank(s) ? null : s.trim();
    }
}
