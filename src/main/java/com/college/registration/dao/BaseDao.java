package com.college.registration.dao;

import java.util.Map;

import org.hibernate.LockMode;
import org.hibernate.LockOptions;
import org.hibernate.Session;
import org.hibernate.SessionFactory;
import org.hibernate.query.Query;
import org.springframework.beans.factory.annotation.Autowired;

import com.college.registration.util.PageResult;

/**
 * Common persistence helpers. All access goes through Hibernate with named parameters
 * (never string concatenation of user input), inside transactions opened by the service layer.
 */
public abstract class BaseDao<T> {

    @Autowired
    protected SessionFactory sessionFactory;

    private final Class<T> entityClass;

    protected BaseDao(Class<T> entityClass) {
        this.entityClass = entityClass;
    }

    protected Session session() {
        return sessionFactory.getCurrentSession();
    }

    public T findById(Long id) {
        return id == null ? null : session().get(entityClass, id);
    }

    /** Loads the row with SELECT ... FOR UPDATE so concurrent transactions queue behind it. */
    public T findByIdForUpdate(Long id) {
        return id == null ? null : session().get(entityClass, id, new LockOptions(LockMode.PESSIMISTIC_WRITE));
    }

    public void save(T entity) {
        session().save(entity);
    }

    public void saveOrUpdate(T entity) {
        session().saveOrUpdate(entity);
    }

    public void flush() {
        session().flush();
    }

    public void refresh(T entity) {
        session().refresh(entity);
    }

    public long count() {
        return session().createQuery("select count(e) from " + entityClass.getSimpleName() + " e", Long.class)
                .getSingleResult();
    }

    protected <R> Query<R> bind(Query<R> query, Map<String, Object> params) {
        for (Map.Entry<String, Object> p : params.entrySet()) {
            query.setParameter(p.getKey(), p.getValue());
        }
        return query;
    }

    protected <R> PageResult<R> page(String listHql, String countHql, Class<R> type,
                                     Map<String, Object> params, int page, int size) {
        long total = bind(session().createQuery(countHql, Long.class), params).getSingleResult();
        int totalPages = (int) Math.max(1, (total + size - 1) / size);
        int current = Math.min(Math.max(page, 1), totalPages);
        Query<R> query = bind(session().createQuery(listHql, type), params);
        query.setFirstResult((current - 1) * size);
        query.setMaxResults(size);
        return new PageResult<R>(query.getResultList(), current, size, total);
    }
}
