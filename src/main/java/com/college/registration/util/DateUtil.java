package com.college.registration.util;

import java.time.LocalDate;
import java.time.format.DateTimeParseException;
import java.util.Date;

/** Date helpers built on java.time (Java 8) but exposing java.util.Date for JSTL and Hibernate. */
public final class DateUtil {

    private DateUtil() {
    }

    /** Today at 00:00 in the server time zone. */
    public static Date today() {
        return java.sql.Date.valueOf(LocalDate.now());
    }

    /** True when the given date lies strictly before today. */
    public static boolean isPast(Date d) {
        return d != null && d.before(today());
    }

    /** Strict yyyy-MM-dd parser (the format produced by HTML date inputs). Returns null when invalid. */
    public static Date parse(String value) {
        if (value == null || value.trim().isEmpty()) {
            return null;
        }
        try {
            return java.sql.Date.valueOf(LocalDate.parse(value.trim()));
        } catch (DateTimeParseException ex) {
            return null;
        }
    }

    /** Academic year label such as 2026-27; the year starts in June. */
    public static String currentAcademicYear() {
        return academicYearFor(LocalDate.now());
    }

    public static String academicYearFor(LocalDate date) {
        int start = date.getMonthValue() >= 6 ? date.getYear() : date.getYear() - 1;
        int end = (start + 1) % 100;
        return start + "-" + (end < 10 ? "0" + end : String.valueOf(end));
    }
}
