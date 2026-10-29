package com.college.registration.dao;

import java.util.Date;
import java.util.List;

import javax.persistence.TemporalType;

import org.springframework.stereotype.Repository;

import com.college.registration.entity.Announcement;

@Repository
public class AnnouncementDao extends BaseDao<Announcement> {

    public AnnouncementDao() {
        super(Announcement.class);
    }

    public List<Announcement> findAllOrdered() {
        return session().createQuery("from Announcement a order by a.publishDate desc, a.id desc",
                Announcement.class).getResultList();
    }

    /** Published, already started and not yet expired. */
    public List<Announcement> findActive(Date today) {
        return session().createQuery("from Announcement a where a.published = true and a.publishDate <= :today"
                + " and (a.expiryDate is null or a.expiryDate >= :today) order by a.publishDate desc, a.id desc",
                Announcement.class).setParameter("today", today, TemporalType.DATE).getResultList();
    }
}
