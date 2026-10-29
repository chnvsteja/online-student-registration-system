package com.college.registration.service;

import static org.junit.Assert.fail;

import org.junit.Test;

import com.college.registration.util.BusinessException;

public class LoginAttemptServiceTest {

    @Test
    public void locksAfterFiveFailuresAndResetsOnSuccess() {
        LoginAttemptService s = new LoginAttemptService();
        for (int i = 0; i < 4; i++) {
            s.recordFailure("k");
            s.checkAllowed("k");                       // still allowed
        }
        s.recordSuccess("k");                          // counter cleared
        for (int i = 0; i < 4; i++) {
            s.recordFailure("k");
        }
        s.checkAllowed("k");                           // 4 failures after reset: allowed
        s.recordFailure("k");                          // 5th failure -> locked
        try {
            s.checkAllowed("k");
            fail("expected the account to be locked");
        } catch (BusinessException expected) {
            // ok
        }
        s.checkAllowed("other");                       // other keys unaffected
    }
}
