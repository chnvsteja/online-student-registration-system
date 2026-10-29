package com.college.registration.dao;

import java.util.List;

import org.springframework.stereotype.Repository;

import com.college.registration.entity.Department;

@Repository
public class DepartmentDao extends BaseDao<Department> {

    public DepartmentDao() {
        super(Department.class);
    }

    public List<Department> findAllOrdered() {
        return session().createQuery("from Department d order by d.name", Department.class).getResultList();
    }

    public List<Department> findActive() {
        return session().createQuery("from Department d where d.active = true order by d.name", Department.class)
                .getResultList();
    }

    public boolean codeTaken(String code, Long excludeId) {
        String hql = "select count(d) from Department d where upper(d.code) = :c"
                + (excludeId != null ? " and d.id <> :x" : "");
        org.hibernate.query.Query<Long> q = session().createQuery(hql, Long.class)
                .setParameter("c", code.trim().toUpperCase());
        if (excludeId != null) {
            q.setParameter("x", excludeId);
        }
        return q.getSingleResult() > 0;
    }

    public boolean nameTaken(String name, Long excludeId) {
        String hql = "select count(d) from Department d where lower(d.name) = :n"
                + (excludeId != null ? " and d.id <> :x" : "");
        org.hibernate.query.Query<Long> q = session().createQuery(hql, Long.class)
                .setParameter("n", name.trim().toLowerCase());
        if (excludeId != null) {
            q.setParameter("x", excludeId);
        }
        return q.getSingleResult() > 0;
    }
}
