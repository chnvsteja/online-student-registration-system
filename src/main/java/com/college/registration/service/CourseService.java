package com.college.registration.service;

import java.util.ArrayList;
import java.util.Date;
import java.util.HashMap;
import java.util.LinkedHashMap;
import java.util.List;
import java.util.Map;

import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import com.college.registration.dao.CourseDao;
import com.college.registration.dao.DepartmentDao;
import com.college.registration.dao.EnrollmentDao;
import com.college.registration.dao.StudentDao;
import com.college.registration.entity.Course;
import com.college.registration.entity.Department;
import com.college.registration.entity.Enrollment;
import com.college.registration.entity.EnrollmentStatus;
import com.college.registration.entity.Student;
import com.college.registration.util.BusinessException;
import com.college.registration.util.DateUtil;
import com.college.registration.util.ExceptionUtil;
import com.college.registration.util.ValidationUtil;

@Service
@Transactional
public class CourseService {

    @Autowired
    private CourseDao courseDao;
    @Autowired
    private DepartmentDao departmentDao;
    @Autowired
    private EnrollmentDao enrollmentDao;
    @Autowired
    private StudentDao studentDao;

    @Transactional(readOnly = true)
    public List<Course> all() {
        return courseDao.findAllOrdered();
    }

    @Transactional(readOnly = true)
    public List<Course> byDepartment(Long departmentId) {
        return courseDao.findByDepartment(departmentId);
    }

    @Transactional(readOnly = true)
    public Course get(Long id) {
        return courseDao.findById(id);
    }

    /** Courses that are open right now (active, active department, deadline not passed). */
    @Transactional(readOnly = true)
    public List<Course> openCourses() {
        return courseDao.findOpen(DateUtil.today());
    }

    /** Open courses annotated with this student's eligibility and current enrollment status. */
    @Transactional(readOnly = true)
    public List<CourseView> coursesForStudent(Long studentId) {
        Student student = studentDao.findById(studentId);
        Map<Long, Enrollment> latest = new HashMap<Long, Enrollment>();
        for (Enrollment e : enrollmentDao.findByStudent(studentId)) {      // newest first
            if (!latest.containsKey(e.getCourse().getId())) {
                latest.put(e.getCourse().getId(), e);
            }
        }
        List<CourseView> views = new ArrayList<CourseView>();
        for (Course c : courseDao.findOpen(DateUtil.today())) {
            CourseView v = new CourseView(c);
            Enrollment e = latest.get(c.getId());
            v.setEnrollmentStatus(e == null ? null : e.getStatus());
            if (e != null && (e.getStatus() == EnrollmentStatus.PENDING || e.getStatus() == EnrollmentStatus.APPROVED)) {
                v.setNote(e.getStatus() == EnrollmentStatus.APPROVED ? "You are enrolled" : "Request pending approval");
            } else if (student == null || !student.isActive()) {
                v.setNote("Account inactive");
            } else if (c.getSeatsAvailable() <= 0) {
                v.setNote("Course is full");
            } else if (c.getSemester() != student.getCurrentSemester()) {
                v.setNote("Offered for semester " + c.getSemester());
            } else {
                v.setEligible(true);
            }
            views.add(v);
        }
        return views;
    }

    @Transactional(readOnly = true)
    public Map<String, String> validate(Map<String, String> f, Long editingId) {
        Map<String, String> e = new LinkedHashMap<String, String>();
        String code = f.get("code") == null ? "" : f.get("code").trim().toUpperCase();
        if (!ValidationUtil.isCode(code)) {
            e.put("code", "Course code must be 2-20 characters: capital letters, digits or hyphen (e.g. CSE101).");
        } else if (courseDao.codeTaken(code, editingId)) {
            e.put("code", "A course with this code already exists.");
        }
        String title = f.get("title");
        if (ValidationUtil.isBlank(title) || title.trim().length() < 3 || title.trim().length() > 150) {
            e.put("title", "Title must be 3-150 characters.");
        }
        String desc = f.get("description");
        if (desc != null && desc.trim().length() > 500) {
            e.put("description", "Description must not exceed 500 characters.");
        }
        Long deptId = ValidationUtil.toLong(f.get("departmentId"));
        Department d = deptId == null ? null : departmentDao.findById(deptId);
        if (d == null) {
            e.put("departmentId", "Please select a department.");
        } else if (!d.isActive() && editingId == null) {
            e.put("departmentId", "Courses can only be added to active departments.");
        }
        int credits = ValidationUtil.toInt(f.get("credits"), -1);
        if (credits < 1 || credits > 10) {
            e.put("credits", "Credits must be between 1 and 10.");
        }
        int semester = ValidationUtil.toInt(f.get("semester"), -1);
        if (semester < 1 || semester > StudentService.MAX_SEMESTER) {
            e.put("semester", "Semester must be between 1 and " + StudentService.MAX_SEMESTER + ".");
        }
        if (!ValidationUtil.isAcademicYear(f.get("academicYear"))) {
            e.put("academicYear", "Use the format 2026-27.");
        }
        int capacity = ValidationUtil.toInt(f.get("capacity"), -1);
        if (capacity < 1 || capacity > 1000) {
            e.put("capacity", "Capacity must be between 1 and 1000.");
        } else if (editingId != null) {
            Course existing = courseDao.findById(editingId);
            if (existing != null && capacity < existing.getSeatsTaken()) {
                e.put("capacity", "Capacity cannot be lower than the " + existing.getSeatsTaken()
                        + " seat(s) already approved.");
            }
        }
        Date deadline = DateUtil.parse(f.get("enrollmentDeadline"));
        if (deadline == null) {
            e.put("enrollmentDeadline", "Enter a valid enrollment deadline.");
        } else if (editingId == null && DateUtil.isPast(deadline)) {
            e.put("enrollmentDeadline", "The deadline cannot be in the past for a new course.");
        }
        return e;
    }

    public Course create(Map<String, String> f) {
        Course c = new Course();
        apply(c, f);
        c.setSeatsTaken(0);
        c.setActive(true);
        try {
            courseDao.save(c);
            courseDao.flush();
        } catch (RuntimeException ex) {
            if (ExceptionUtil.isConstraintViolation(ex)) {
                throw new BusinessException("A course with this code already exists.");
            }
            throw ex;
        }
        return c;
    }

    public void update(Long id, Map<String, String> f) {
        Course c = courseDao.findByIdForUpdate(id);     // lock: capacity must stay consistent with approvals
        if (c == null) {
            throw new BusinessException("Course not found.");
        }
        apply(c, f);
        if (c.getCapacity() < c.getSeatsTaken()) {
            throw new BusinessException("Capacity cannot be lower than the seats already approved.");
        }
        try {
            courseDao.flush();
        } catch (RuntimeException ex) {
            if (ExceptionUtil.isConstraintViolation(ex)) {
                throw new BusinessException("A course with this code already exists.");
            }
            throw ex;
        }
    }

    public void setActive(Long id, boolean active) {
        Course c = courseDao.findById(id);
        if (c == null) {
            throw new BusinessException("Course not found.");
        }
        c.setActive(active);
    }

    private void apply(Course c, Map<String, String> f) {
        c.setCode(f.get("code").trim().toUpperCase());
        c.setTitle(f.get("title").trim());
        String desc = f.get("description");
        c.setDescription(ValidationUtil.isBlank(desc) ? null : desc.trim());
        c.setDepartment(departmentDao.findById(ValidationUtil.toLong(f.get("departmentId"))));
        c.setCredits(ValidationUtil.toInt(f.get("credits"), 3));
        c.setSemester(ValidationUtil.toInt(f.get("semester"), 1));
        c.setAcademicYear(f.get("academicYear").trim());
        c.setCapacity(ValidationUtil.toInt(f.get("capacity"), 60));
        c.setEnrollmentDeadline(DateUtil.parse(f.get("enrollmentDeadline")));
    }
}
