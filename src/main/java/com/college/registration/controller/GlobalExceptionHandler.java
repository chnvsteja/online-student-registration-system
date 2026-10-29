package com.college.registration.controller;

import org.springframework.web.bind.ServletRequestBindingException;

import org.apache.commons.logging.Log;
import org.apache.commons.logging.LogFactory;
import org.springframework.beans.TypeMismatchException;
import org.springframework.http.HttpStatus;
import org.springframework.web.HttpRequestMethodNotSupportedException;
import org.springframework.web.bind.annotation.ControllerAdvice;
import org.springframework.web.bind.annotation.ExceptionHandler;
import org.springframework.web.servlet.ModelAndView;

import com.college.registration.util.BusinessException;

/** Turns exceptions into friendly pages. Stack traces are logged on the server and never shown. */
@ControllerAdvice
public class GlobalExceptionHandler {

    private static final Log LOG = LogFactory.getLog(GlobalExceptionHandler.class);

    @ExceptionHandler(BusinessException.class)
    public ModelAndView business(BusinessException ex) {
        return page(HttpStatus.BAD_REQUEST, "Request not completed", ex.getMessage());
    }

    @ExceptionHandler({TypeMismatchException.class, ServletRequestBindingException.class})
    public ModelAndView badRequest(Exception ex) {
        return page(HttpStatus.BAD_REQUEST, "Invalid request", "The request could not be understood.");
    }

    @ExceptionHandler(HttpRequestMethodNotSupportedException.class)
    public ModelAndView methodNotAllowed(Exception ex) {
        return page(HttpStatus.METHOD_NOT_ALLOWED, "Not allowed", "This action is not supported for the address you used.");
    }

    @ExceptionHandler(Exception.class)
    public ModelAndView unexpected(Exception ex) {
        LOG.error("Unhandled exception", ex);
        return page(HttpStatus.INTERNAL_SERVER_ERROR, "Something went wrong",
                "An unexpected error occurred. Please try again, or contact the administration if it keeps happening.");
    }

    private ModelAndView page(HttpStatus status, String title, String message) {
        ModelAndView mav = new ModelAndView("error/500");
        mav.setStatus(status);
        mav.addObject("errorCode", status.value());
        mav.addObject("errorTitle", title);
        mav.addObject("errorMessage", message);
        return mav;
    }
}
