package com.college.registration.util;

/**
 * A rule violation whose message is safe to show to the user.
 * Being a RuntimeException it also rolls back the surrounding transaction.
 */
public class BusinessException extends RuntimeException {

    private static final long serialVersionUID = 1L;

    public BusinessException(String message) {
        super(message);
    }
}
