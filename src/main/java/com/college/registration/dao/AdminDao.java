package com.college.registration.dao;

import org.springframework.stereotype.Repository;

import com.college.registration.entity.Admin;

@Repository
public class AdminDao extends BaseDao<Admin> {

    public AdminDao() {
        super(Admin.class);
    }

    public Admin findByUsername(String username) {
        if (username == null) {
            return null;
        }
        return session().createQuery("from Admin a where lower(a.username) = :u", Admin.class)
                .setParameter("u", username.trim().toLowerCase()).uniqueResult();
    }
}
