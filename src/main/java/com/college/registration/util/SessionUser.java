package com.college.registration.util;

import java.io.Serializable;

/** Minimal identity kept in the HTTP session after login (never contains a password). */
public class SessionUser implements Serializable {

    private static final long serialVersionUID = 1L;

    private final Long id;
    private final String role;
    private final String displayName;
    /** Registration number for students, username for administrators. */
    private final String identifier;

    public SessionUser(Long id, String role, String displayName, String identifier) {
        this.id = id;
        this.role = role;
        this.displayName = displayName;
        this.identifier = identifier;
    }

    public Long getId() {
        return id;
    }

    public String getRole() {
        return role;
    }

    public String getDisplayName() {
        return displayName;
    }

    public String getIdentifier() {
        return identifier;
    }

    public boolean isAdmin() {
        return Constants.ROLE_ADMIN.equals(role);
    }

    public boolean isStudent() {
        return Constants.ROLE_STUDENT.equals(role);
    }
}
