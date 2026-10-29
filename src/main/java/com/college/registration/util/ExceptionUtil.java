package com.college.registration.util;

import java.sql.SQLIntegrityConstraintViolationException;

/** Helpers for inspecting exception chains. */
public final class ExceptionUtil {

    private ExceptionUtil() {
    }

    /** True when any cause is a database integrity (unique / foreign key) violation. */
    public static boolean isConstraintViolation(Throwable t) {
        int guard = 0;
        while (t != null && guard++ < 15) {
            if (t instanceof org.hibernate.exception.ConstraintViolationException
                    || t instanceof SQLIntegrityConstraintViolationException
                    || t instanceof org.springframework.dao.DataIntegrityViolationException) {
                return true;
            }
            t = t.getCause();
        }
        return false;
    }
}
