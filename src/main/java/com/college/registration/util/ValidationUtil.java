package com.college.registration.util;

import java.util.regex.Pattern;

/** Reusable server-side validation rules. */
public final class ValidationUtil {

    private static final Pattern EMAIL = Pattern.compile("^[A-Za-z0-9._%+-]+@[A-Za-z0-9.-]+\\.[A-Za-z]{2,}$");
    private static final Pattern PHONE = Pattern.compile("^\\+?[0-9]{10,13}$");
    private static final Pattern PERSON_NAME = Pattern.compile("^[\\p{L}][\\p{L} .'-]{0,59}$");
    private static final Pattern CODE = Pattern.compile("^[A-Z0-9][A-Z0-9-]{1,19}$");
    private static final Pattern ACADEMIC_YEAR = Pattern.compile("^(20[0-9]{2})-([0-9]{2})$");

    private ValidationUtil() {
    }

    public static boolean isBlank(String s) {
        return s == null || s.trim().isEmpty();
    }

    public static boolean isEmail(String s) {
        return s != null && s.length() <= 150 && EMAIL.matcher(s.trim()).matches();
    }

    public static boolean isPhone(String s) {
        return s != null && PHONE.matcher(s.trim()).matches();
    }

    public static boolean isPersonName(String s) {
        return s != null && PERSON_NAME.matcher(s.trim()).matches();
    }

    /** Course / department codes: upper-case letters, digits and hyphen, 2-20 characters. */
    public static boolean isCode(String s) {
        return s != null && CODE.matcher(s.trim()).matches();
    }

    /** Format YYYY-YY where the second part is the following year, e.g. 2026-27. */
    public static boolean isAcademicYear(String s) {
        if (s == null) {
            return false;
        }
        java.util.regex.Matcher m = ACADEMIC_YEAR.matcher(s.trim());
        if (!m.matches()) {
            return false;
        }
        int start = Integer.parseInt(m.group(1));
        int end = Integer.parseInt(m.group(2));
        return (start + 1) % 100 == end;
    }

    /**
     * Password policy: 8-72 characters (BCrypt only reads the first 72 bytes),
     * at least one letter and one digit.
     */
    public static boolean isStrongPassword(String pw) {
        if (pw == null || pw.length() < 8 || pw.length() > 72) {
            return false;
        }
        boolean letter = false;
        boolean digit = false;
        for (int i = 0; i < pw.length(); i++) {
            char c = pw.charAt(i);
            if (Character.isLetter(c)) {
                letter = true;
            } else if (Character.isDigit(c)) {
                digit = true;
            }
        }
        return letter && digit;
    }

    /** Parses an int, returning {@code fallback} for null, empty or malformed text. */
    public static int toInt(String s, int fallback) {
        try {
            return Integer.parseInt(s.trim());
        } catch (Exception ex) {
            return fallback;
        }
    }

    /** Parses a Long, returning null for null, empty or malformed text. */
    public static Long toLong(String s) {
        try {
            return Long.valueOf(s.trim());
        } catch (Exception ex) {
            return null;
        }
    }
}
