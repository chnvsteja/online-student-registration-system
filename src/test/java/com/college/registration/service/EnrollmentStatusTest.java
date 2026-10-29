package com.college.registration.service;

import static org.junit.Assert.assertEquals;
import static org.junit.Assert.assertNull;

import org.junit.Test;

import com.college.registration.entity.EnrollmentStatus;

public class EnrollmentStatusTest {

    @Test
    public void parsesRequestParameters() {
        assertEquals(EnrollmentStatus.PENDING, EnrollmentStatus.fromParam("pending"));
        assertEquals(EnrollmentStatus.APPROVED, EnrollmentStatus.fromParam(" APPROVED "));
        assertNull(EnrollmentStatus.fromParam("bogus"));
        assertNull(EnrollmentStatus.fromParam(""));
        assertNull(EnrollmentStatus.fromParam(null));
    }
}
