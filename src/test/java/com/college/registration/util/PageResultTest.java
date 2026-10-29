package com.college.registration.util;

import static org.junit.Assert.assertEquals;
import static org.junit.Assert.assertFalse;
import static org.junit.Assert.assertTrue;

import java.util.Arrays;
import java.util.Collections;

import org.junit.Test;

public class PageResultTest {

    @Test
    public void pagingMetadata() {
        PageResult<String> p = new PageResult<String>(Arrays.asList("a", "b"), 3, 10, 22);
        assertEquals(3, p.getTotalPages());
        assertTrue(p.isHasPrevious());
        assertFalse(p.isHasNext());
        assertEquals(21, p.getFrom());
        assertEquals(22, p.getTo());
    }

    @Test
    public void emptyResult() {
        PageResult<String> p = new PageResult<String>(Collections.<String>emptyList(), 1, 10, 0);
        assertEquals(1, p.getTotalPages());
        assertTrue(p.isEmpty());
        assertEquals(0, p.getFrom());
        assertEquals(0, p.getTo());
    }
}
