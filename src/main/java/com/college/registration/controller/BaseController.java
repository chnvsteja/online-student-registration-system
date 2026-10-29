package com.college.registration.controller;

import javax.servlet.http.HttpSession;

import com.college.registration.util.Constants;
import com.college.registration.util.SessionUser;

/** Shared helpers for controllers. Authorization itself is enforced by SecurityInterceptor. */
public abstract class BaseController {

    protected SessionUser user(HttpSession session) {
        return (SessionUser) session.getAttribute(Constants.SESSION_USER);
    }

    protected Long userId(HttpSession session) {
        SessionUser u = user(session);
        return u == null ? null : u.getId();
    }
}
