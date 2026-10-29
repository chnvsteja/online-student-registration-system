package com.college.registration.dao;

import java.util.Date;
import java.util.List;

import javax.persistence.TemporalType;

import org.springframework.stereotype.Repository;

import com.college.registration.entity.Course;

@Repository
public class CourseDao extends BaseDao<Course> {

    public CourseDao() {
        super(Course.class);
    }

    public List<Course> findAllOrdered() {
        return session().createQuery("select c from Course c join fetch c.department order by c.code", Course.class)
                .getResultList();
    }

    /** Active courses of active departments whose enrollment deadline has not passed. */
    public List<Course> findOpen(Date today) {
        return session().createQuery("select c from Course c join fetch c.department d"
                + " where c.active = true and d.active = true and c.enrollmentDeadline >= :today"
                + " order by d.name, c.semester, c.code", Course.class)
                .setParameter("today", today, TemporalType.DATE).getResultList();
    }

    public Course findByCode(String code) {
        return session().createQuery("from Course c where upper(c.code) = :c", Course.class)
                .setParameter("c", code.trim().toUpperCase()).uniqueResult();
    }

    public boolean codeTaken(String code, Long excludeId) {
        String hql = "select count(c) from Course c where upper(c.code) = :c"
                + (excludeId != null ? " and c.id <> :x" : "");
        org.hibernate.query.Query<Long> q = session().createQuery(hql, Long.class)
                .setParameter("c", code.trim().toUpperCase());
        if (excludeId != null) {
            q.setParameter("x", excludeId);
        }
        return q.getSingleResult() > 0;
    }

    public List<Course> findByDepartment(Long departmentId) {
        return session().createQuery("select c from Course c join fetch c.department where c.department.id = :d"
                + " order by c.semester, c.code", Course.class).setParameter("d", departmentId).getResultList();
    }

    public long countActiveByDepartment(Long departmentId) {
        return session().createQuery(
                "select count(c) from Course c where c.department.id = :d and c.active = true", Long.class)
                .setParameter("d", departmentId).getSingleResult();
    }
}
