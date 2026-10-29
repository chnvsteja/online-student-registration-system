package com.college.registration.service;

import java.util.concurrent.ConcurrentHashMap;

import org.springframework.stereotype.Service;

import com.college.registration.util.BusinessException;

/**
 * In-memory brute-force protection: after 5 consecutive failures for the same
 * (client address + account) the login is blocked for 15 minutes.
 */
@Service
public class LoginAttemptService {

    private static final int MAX_FAILURES = 5;
    private static final long LOCK_MILLIS = 15L * 60L * 1000L;
    private static final int PURGE_THRESHOLD = 5000;

    private static final class Attempt {
        int failures;
        long lockedUntil;
        long lastFailure;
    }

    private final ConcurrentHashMap<String, Attempt> attempts = new ConcurrentHashMap<String, Attempt>();

    public void checkAllowed(String key) {
        Attempt a = attempts.get(key);
        long now = System.currentTimeMillis();
        if (a != null && a.lockedUntil > now) {
            long minutes = (a.lockedUntil - now + 59999L) / 60000L;
            throw new BusinessException("Too many failed login attempts. Please try again in "
                    + minutes + " minute" + (minutes == 1 ? "" : "s") + ".");
        }
    }

    public void recordFailure(String key) {
        final long now = System.currentTimeMillis();
        if (attempts.size() > PURGE_THRESHOLD) {
            for (java.util.Map.Entry<String, Attempt> e : attempts.entrySet()) {
                Attempt a = e.getValue();
                if (a.lockedUntil < now && now - a.lastFailure > LOCK_MILLIS) {
                    attempts.remove(e.getKey());
                }
            }
        }
        Attempt a = attempts.computeIfAbsent(key, k -> new Attempt());
        synchronized (a) {
            if (a.lockedUntil > 0 && a.lockedUntil <= now) {
                a.failures = 0;
                a.lockedUntil = 0;
            }
            a.failures++;
            a.lastFailure = now;
            if (a.failures >= MAX_FAILURES) {
                a.lockedUntil = now + LOCK_MILLIS;
            }
        }
    }

    public void recordSuccess(String key) {
        attempts.remove(key);
    }
}
