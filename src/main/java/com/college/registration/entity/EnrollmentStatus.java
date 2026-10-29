package com.college.registration.entity;

/** Lifecycle of an enrollment request. */
public enum EnrollmentStatus {
    PENDING("Pending"),
    APPROVED("Approved"),
    REJECTED("Rejected"),
    CANCELLED("Cancelled");

    private final String label;

    EnrollmentStatus(String label) {
        this.label = label;
    }

    public String getLabel() {
        return label;
    }

    /** Parses a request parameter; returns null for blank or unknown values. */
    public static EnrollmentStatus fromParam(String value) {
        if (value == null || value.trim().isEmpty()) {
            return null;
        }
        try {
            return EnrollmentStatus.valueOf(value.trim().toUpperCase());
        } catch (IllegalArgumentException ex) {
            return null;
        }
    }
}
