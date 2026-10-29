package com.college.registration.service;

import org.apache.commons.logging.Log;
import org.apache.commons.logging.LogFactory;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.context.ApplicationListener;
import org.springframework.context.event.ContextRefreshedEvent;
import org.springframework.stereotype.Component;

/** Runs once after the Spring context is ready and seeds the first administrator if needed. */
@Component
public class AdminBootstrap implements ApplicationListener<ContextRefreshedEvent> {

    private static final Log LOG = LogFactory.getLog(AdminBootstrap.class);

    @Autowired
    private AdminService adminService;

    private boolean done;

    @Override
    public synchronized void onApplicationEvent(ContextRefreshedEvent event) {
        if (done) {
            return;
        }
        done = true;
        try {
            adminService.createInitialAdminIfNeeded();
        } catch (RuntimeException ex) {
            // Typically: the database tables are missing because setup.sql has not been run yet.
            LOG.error("Could not seed the initial administrator. Have you run database/setup.sql? " + ex.getMessage());
        }
    }
}
