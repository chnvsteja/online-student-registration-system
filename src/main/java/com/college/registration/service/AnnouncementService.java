package com.college.registration.service;

import java.util.Date;
import java.util.LinkedHashMap;
import java.util.List;
import java.util.Map;

import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import com.college.registration.dao.AnnouncementDao;
import com.college.registration.entity.Announcement;
import com.college.registration.util.BusinessException;
import com.college.registration.util.DateUtil;
import com.college.registration.util.ValidationUtil;

@Service
@Transactional
public class AnnouncementService {

    @Autowired
    private AnnouncementDao announcementDao;

    @Transactional(readOnly = true)
    public List<Announcement> all() {
        return announcementDao.findAllOrdered();
    }

    @Transactional(readOnly = true)
    public List<Announcement> active() {
        return announcementDao.findActive(DateUtil.today());
    }

    @Transactional(readOnly = true)
    public Announcement get(Long id) {
        return announcementDao.findById(id);
    }

    public Map<String, String> validate(Map<String, String> f) {
        Map<String, String> e = new LinkedHashMap<String, String>();
        String title = f.get("title");
        if (ValidationUtil.isBlank(title) || title.trim().length() < 3 || title.trim().length() > 200) {
            e.put("title", "Title must be 3-200 characters.");
        }
        String message = f.get("message");
        if (ValidationUtil.isBlank(message)) {
            e.put("message", "Message is required.");
        } else if (message.trim().length() > 5000) {
            e.put("message", "Message must not exceed 5000 characters.");
        }
        Date publish = DateUtil.parse(f.get("publishDate"));
        if (publish == null) {
            e.put("publishDate", "Enter a valid publication date.");
        }
        if (!ValidationUtil.isBlank(f.get("expiryDate"))) {
            Date expiry = DateUtil.parse(f.get("expiryDate"));
            if (expiry == null) {
                e.put("expiryDate", "Enter a valid expiry date.");
            } else if (publish != null && expiry.before(publish)) {
                e.put("expiryDate", "Expiry date cannot be before the publication date.");
            }
        }
        return e;
    }

    public Announcement create(Map<String, String> f) {
        Announcement a = new Announcement();
        apply(a, f);
        announcementDao.save(a);
        return a;
    }

    public void update(Long id, Map<String, String> f) {
        Announcement a = announcementDao.findById(id);
        if (a == null) {
            throw new BusinessException("Announcement not found.");
        }
        apply(a, f);
    }

    public void setPublished(Long id, boolean published) {
        Announcement a = announcementDao.findById(id);
        if (a == null) {
            throw new BusinessException("Announcement not found.");
        }
        a.setPublished(published);
    }

    private void apply(Announcement a, Map<String, String> f) {
        a.setTitle(f.get("title").trim());
        a.setMessage(f.get("message").trim());
        a.setPublishDate(DateUtil.parse(f.get("publishDate")));
        a.setExpiryDate(DateUtil.parse(f.get("expiryDate")));
        a.setPublished("on".equals(f.get("published")) || "true".equals(f.get("published")));
    }
}
