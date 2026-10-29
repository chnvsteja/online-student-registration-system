package com.college.registration.dao;

import java.util.LinkedHashMap;
import java.util.List;
import java.util.Map;

import org.springframework.stereotype.Repository;

import com.college.registration.entity.Student;
import com.college.registration.util.PageResult;
import com.college.registration.util.ValidationUtil;

@Repository
public class StudentDao extends BaseDao<Student> {

    public StudentDao() {
        super(Student.class);
    }

    public Student findByEmail(String email) {
        if (email == null) {
            return null;
        }
        return session().createQuery("from Student s where lower(s.email) = :e", Student.class)
                .setParameter("e", email.trim().toLowerCase()).uniqueResult();
    }

    /** Login identifier: e-mail address or registration number. */
    public Student findByLogin(String identifier) {
        if (identifier == null) {
            return null;
        }
        List<Student> list = session()
                .createQuery("from Student s where lower(s.email) = :e or upper(s.registrationNumber) = :r", Student.class)
                .setParameter("e", identifier.trim().toLowerCase())
                .setParameter("r", identifier.trim().toUpperCase())
                .setMaxResults(1).getResultList();
        return list.isEmpty() ? null : list.get(0);
    }

    public boolean emailTaken(String email, Long excludeId) {
        String hql = "select count(s) from Student s where lower(s.email) = :e"
                + (excludeId != null ? " and s.id <> :x" : "");
        org.hibernate.query.Query<Long> q = session().createQuery(hql, Long.class)
                .setParameter("e", email.trim().toLowerCase());
        if (excludeId != null) {
            q.setParameter("x", excludeId);
        }
        return q.getSingleResult() > 0;
    }

    public PageResult<Student> search(StudentFilter f, int page, int size) {
        Map<String, Object> params = new LinkedHashMap<String, Object>();
        String where = where(f, params);
        return page("select s from Student s join fetch s.department" + where + " order by s.createdAt desc, s.id desc",
                "select count(s) from Student s" + where, Student.class, params, page, size);
    }

    public List<Student> searchAll(StudentFilter f) {
        Map<String, Object> params = new LinkedHashMap<String, Object>();
        String where = where(f, params);
        return bind(session().createQuery("select s from Student s join fetch s.department" + where
                + " order by s.registrationNumber", Student.class), params).getResultList();
    }

    private String where(StudentFilter f, Map<String, Object> params) {
        StringBuilder w = new StringBuilder(" where 1 = 1");
        if (f == null) {
            return w.toString();
        }
        if (!ValidationUtil.isBlank(f.getQ())) {
            w.append(" and (lower(concat(s.firstName, ' ', s.lastName)) like :q"
                    + " or lower(s.registrationNumber) like :q or lower(s.email) like :q)");
            params.put("q", "%" + f.getQ().trim().toLowerCase() + "%");
        }
        if (f.getDepartmentId() != null) {
            w.append(" and s.department.id = :dep");
            params.put("dep", f.getDepartmentId());
        }
        if (!ValidationUtil.isBlank(f.getProgram())) {
            w.append(" and lower(s.program) like :prog");
            params.put("prog", "%" + f.getProgram().trim().toLowerCase() + "%");
        }
        if (f.getActive() != null) {
            w.append(" and s.active = :act");
            params.put("act", f.getActive());
        }
        return w.toString();
    }

    public List<Student> findRecent(int n) {
        return session().createQuery("select s from Student s join fetch s.department order by s.createdAt desc, s.id desc",
                Student.class).setMaxResults(n).getResultList();
    }

    public List<Student> findByDepartment(Long departmentId) {
        return session().createQuery("from Student s where s.department.id = :d order by s.firstName, s.lastName",
                Student.class).setParameter("d", departmentId).getResultList();
    }

    public long countActive() {
        return session().createQuery("select count(s) from Student s where s.active = true", Long.class)
                .getSingleResult();
    }

    public long countByDepartment(Long departmentId) {
        return session().createQuery("select count(s) from Student s where s.department.id = :d", Long.class)
                .setParameter("d", departmentId).getSingleResult();
    }
}
