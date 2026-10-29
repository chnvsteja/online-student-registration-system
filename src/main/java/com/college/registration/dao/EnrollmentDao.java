package com.college.registration.dao;

import java.util.Arrays;
import java.util.LinkedHashMap;
import java.util.List;
import java.util.Map;

import org.springframework.stereotype.Repository;

import com.college.registration.entity.Enrollment;
import com.college.registration.entity.EnrollmentStatus;
import com.college.registration.util.PageResult;
import com.college.registration.util.ValidationUtil;

@Repository
public class EnrollmentDao extends BaseDao<Enrollment> {

    private static final String FETCH_ALL = "select e from Enrollment e"
            + " join fetch e.student s join fetch s.department"
            + " join fetch e.course c join fetch c.department d"
            + " left join fetch e.decidedBy";

    private static final List<EnrollmentStatus> LIVE =
            Arrays.asList(EnrollmentStatus.PENDING, EnrollmentStatus.APPROVED);

    public EnrollmentDao() {
        super(Enrollment.class);
    }

    public Enrollment findDetail(Long id) {
        return session().createQuery(FETCH_ALL + " where e.id = :id", Enrollment.class)
                .setParameter("id", id).uniqueResult();
    }

    public PageResult<Enrollment> search(EnrollmentFilter f, int page, int size) {
        Map<String, Object> params = new LinkedHashMap<String, Object>();
        String where = where(f, params);
        return page(FETCH_ALL + where + " order by e.requestedAt desc, e.id desc",
                "select count(e) from Enrollment e join e.student s join e.course c join c.department d" + where,
                Enrollment.class, params, page, size);
    }

    private String where(EnrollmentFilter f, Map<String, Object> params) {
        StringBuilder w = new StringBuilder(" where 1 = 1");
        if (f == null) {
            return w.toString();
        }
        if (!ValidationUtil.isBlank(f.getStudent())) {
            w.append(" and (lower(concat(s.firstName, ' ', s.lastName)) like :sq"
                    + " or lower(s.registrationNumber) like :sq or lower(s.email) like :sq)");
            params.put("sq", "%" + f.getStudent().trim().toLowerCase() + "%");
        }
        if (!ValidationUtil.isBlank(f.getCourse())) {
            w.append(" and (lower(c.code) like :cq or lower(c.title) like :cq)");
            params.put("cq", "%" + f.getCourse().trim().toLowerCase() + "%");
        }
        if (f.getDepartmentId() != null) {
            w.append(" and d.id = :dep");
            params.put("dep", f.getDepartmentId());
        }
        if (f.getSemester() != null) {
            w.append(" and c.semester = :sem");
            params.put("sem", f.getSemester());
        }
        if (f.getStatus() != null) {
            w.append(" and e.status = :st");
            params.put("st", f.getStatus());
        }
        return w.toString();
    }

    public List<Enrollment> findByStudent(Long studentId) {
        return session().createQuery("select e from Enrollment e join fetch e.course c join fetch c.department"
                + " left join fetch e.decidedBy where e.student.id = :sid order by e.requestedAt desc, e.id desc",
                Enrollment.class).setParameter("sid", studentId).getResultList();
    }

    public List<Enrollment> findByCourse(Long courseId) {
        return session().createQuery("select e from Enrollment e join fetch e.student s join fetch s.department"
                + " where e.course.id = :cid order by e.requestedAt desc, e.id desc", Enrollment.class)
                .setParameter("cid", courseId).getResultList();
    }

    /** The student's PENDING or APPROVED enrollment for this course, if any. */
    public Enrollment findLive(Long studentId, Long courseId) {
        List<Enrollment> list = session().createQuery("from Enrollment e where e.student.id = :sid"
                + " and e.course.id = :cid and e.status in (:st)", Enrollment.class)
                .setParameter("sid", studentId).setParameter("cid", courseId)
                .setParameterList("st", LIVE).setMaxResults(1).getResultList();
        return list.isEmpty() ? null : list.get(0);
    }

    public List<Enrollment> findRecent(int n) {
        return session().createQuery(FETCH_ALL + " order by e.requestedAt desc, e.id desc", Enrollment.class)
                .setMaxResults(n).getResultList();
    }

    /** Latest approved/rejected decisions for a student (used for dashboard notifications). */
    public List<Enrollment> findRecentDecisions(Long studentId, int n) {
        return session().createQuery("select e from Enrollment e join fetch e.course c join fetch c.department"
                + " where e.student.id = :sid and e.status in (:st) and e.decidedAt is not null"
                + " order by e.decidedAt desc", Enrollment.class)
                .setParameter("sid", studentId)
                .setParameterList("st", Arrays.asList(EnrollmentStatus.APPROVED, EnrollmentStatus.REJECTED))
                .setMaxResults(n).getResultList();
    }

    public long countByStatus(EnrollmentStatus status) {
        return session().createQuery("select count(e) from Enrollment e where e.status = :st", Long.class)
                .setParameter("st", status).getSingleResult();
    }

    /** Requests still waiting for a decision in any course of the department. */
    public long countPendingByDepartment(Long departmentId) {
        return session().createQuery("select count(e) from Enrollment e where e.course.department.id = :d"
                + " and e.status = :st", Long.class)
                .setParameter("d", departmentId).setParameter("st", EnrollmentStatus.PENDING).getSingleResult();
    }

    /**
     * Returns only the course id (no entities are loaded), so the caller can lock the course row
     * BEFORE any entity that references it enters the session and is read with stale data.
     */
    public Long findCourseId(Long enrollmentId) {
        if (enrollmentId == null) {
            return null;
        }
        return session().createQuery("select e.course.id from Enrollment e where e.id = :id", Long.class)
                .setParameter("id", enrollmentId).uniqueResult();
    }
}
