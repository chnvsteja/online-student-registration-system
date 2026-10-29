package com.college.registration.service;

import java.util.LinkedHashMap;
import java.util.List;
import java.util.Map;

import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import com.college.registration.dao.CourseDao;
import com.college.registration.dao.DepartmentDao;
import com.college.registration.dao.EnrollmentDao;
import com.college.registration.entity.Department;
import com.college.registration.util.BusinessException;
import com.college.registration.util.ExceptionUtil;
import com.college.registration.util.ValidationUtil;

@Service
@Transactional
public class DepartmentService {

    @Autowired
    private DepartmentDao departmentDao;
    @Autowired
    private CourseDao courseDao;
    @Autowired
    private EnrollmentDao enrollmentDao;

    @Transactional(readOnly = true)
    public List<Department> all() {
        return departmentDao.findAllOrdered();
    }

    @Transactional(readOnly = true)
    public List<Department> active() {
        return departmentDao.findActive();
    }

    @Transactional(readOnly = true)
    public Department get(Long id) {
        return departmentDao.findById(id);
    }

    @Transactional(readOnly = true)
    public Map<String, String> validate(Map<String, String> f, Long editingId) {
        Map<String, String> e = new LinkedHashMap<String, String>();
        String code = f.get("code") == null ? "" : f.get("code").trim().toUpperCase();
        if (!ValidationUtil.isCode(code)) {
            e.put("code", "Code must be 2-20 characters: capital letters, digits or hyphen (e.g. CSE).");
        } else if (departmentDao.codeTaken(code, editingId)) {
            e.put("code", "This department code already exists.");
        }
        String name = f.get("name");
        if (ValidationUtil.isBlank(name) || name.trim().length() < 3 || name.trim().length() > 120) {
            e.put("name", "Department name must be 3-120 characters.");
        } else if (departmentDao.nameTaken(name, editingId)) {
            e.put("name", "A department with this name already exists.");
        }
        String desc = f.get("description");
        if (desc != null && desc.trim().length() > 500) {
            e.put("description", "Description must not exceed 500 characters.");
        }
        return e;
    }

    public Department create(Map<String, String> f) {
        Department d = new Department();
        apply(d, f);
        d.setActive(true);
        save(d);
        return d;
    }

    public void update(Long id, Map<String, String> f) {
        Department d = departmentDao.findById(id);
        if (d == null) {
            throw new BusinessException("Department not found.");
        }
        apply(d, f);
        try {
            departmentDao.flush();
        } catch (RuntimeException ex) {
            if (ExceptionUtil.isConstraintViolation(ex)) {
                throw new BusinessException("A department with this code or name already exists.");
            }
            throw ex;
        }
    }

    /**
     * Activation is always allowed. Deactivation is refused while the department still has active
     * courses or enrollment requests waiting for a decision.
     */
    public void setActive(Long id, boolean active) {
        Department d = departmentDao.findById(id);
        if (d == null) {
            throw new BusinessException("Department not found.");
        }
        if (!active) {
            long courses = courseDao.countActiveByDepartment(id);
            if (courses > 0) {
                throw new BusinessException("Cannot deactivate: this department still has " + courses
                        + " active course(s). Deactivate those courses first.");
            }
            long pending = enrollmentDao.countPendingByDepartment(id);
            if (pending > 0) {
                throw new BusinessException("Cannot deactivate: " + pending
                        + " enrollment request(s) in this department are still pending.");
            }
        }
        d.setActive(active);
    }

    private void apply(Department d, Map<String, String> f) {
        d.setCode(f.get("code").trim().toUpperCase());
        d.setName(f.get("name").trim());
        String desc = f.get("description");
        d.setDescription(ValidationUtil.isBlank(desc) ? null : desc.trim());
    }

    private void save(Department d) {
        try {
            departmentDao.save(d);
            departmentDao.flush();
        } catch (RuntimeException ex) {
            if (ExceptionUtil.isConstraintViolation(ex)) {
                throw new BusinessException("A department with this code or name already exists.");
            }
            throw ex;
        }
    }
}
