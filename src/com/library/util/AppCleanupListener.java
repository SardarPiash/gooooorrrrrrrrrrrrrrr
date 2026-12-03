package com.library.util;

import com.mysql.cj.jdbc.AbandonedConnectionCleanupThread;

import jakarta.servlet.ServletContextEvent;
import jakarta.servlet.ServletContextListener;
import jakarta.servlet.annotation.WebListener;

import java.sql.Driver;
import java.sql.DriverManager;
import java.util.Enumeration;

/**
 * Runs when Tomcat stops (or redeploys) the application.
 * The MySQL driver starts a small background thread. If we don't stop it,
 * Tomcat prints a "memory leak" warning in the log. Here we stop that thread
 * and un-register the driver that this app registered.
 */
@WebListener
public class AppCleanupListener implements ServletContextListener {

    @Override
    public void contextDestroyed(ServletContextEvent event) {
        // 1. stop MySQL's background cleanup thread
        AbandonedConnectionCleanupThread.checkedShutdown();

        // 2. un-register the JDBC drivers loaded by this web app
        ClassLoader appLoader = Thread.currentThread().getContextClassLoader();
        Enumeration<Driver> drivers = DriverManager.getDrivers();
        while (drivers.hasMoreElements()) {
            Driver driver = drivers.nextElement();
            if (driver.getClass().getClassLoader() == appLoader) {
                try {
                    DriverManager.deregisterDriver(driver);
                } catch (Exception e) {
                    System.out.println("Could not deregister driver: " + e.getMessage());
                }
            }
        }
    }
}
