package com.college.registration.util;

import static org.junit.Assert.assertEquals;
import static org.junit.Assert.assertFalse;
import static org.junit.Assert.assertNotNull;
import static org.junit.Assert.assertNull;
import static org.junit.Assert.assertTrue;

import java.time.LocalDate;
import java.util.Date;

import org.junit.Test;

public class DateUtilTest {

    @Test
    public void academicYearStartsInJune() {
        assertEquals("2026-27", DateUtil.academicYearFor(LocalDate.of(2026, 6, 1)));
        assertEquals("2026-27", DateUtil.academicYearFor(LocalDate.of(2027, 3, 31)));
        assertEquals("2025-26", DateUtil.academicYearFor(LocalDate.of(2026, 5, 31)));
        assertEquals("2099-00", DateUtil.academicYearFor(LocalDate.of(2099, 7, 1)));
    }

    @Test
    public void parsingIsStrict() {
        assertNotNull(DateUtil.parse("2026-10-17"));
        assertNull(DateUtil.parse("17-10-2026"));
        assertNull(DateUtil.parse("2026-02-30"));
        assertNull(DateUtil.parse(""));
        assertNull(DateUtil.parse(null));
    }

    @Test
    public void pastAndFuture() {
        assertTrue(DateUtil.isPast(DateUtil.parse("2000-01-01")));
        assertFalse(DateUtil.isPast(DateUtil.today()));
        assertFalse(DateUtil.isPast(DateUtil.parse("2999-01-01")));
        assertFalse(DateUtil.isPast((Date) null));
    }
}
