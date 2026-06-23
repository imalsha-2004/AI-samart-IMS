package com.smartims.listener;

import jakarta.servlet.ServletContextEvent;
import jakarta.servlet.ServletContextListener;
import jakarta.servlet.annotation.WebListener;
import java.sql.Connection;
import java.sql.Driver;
import java.sql.DriverManager;
import java.sql.SQLException;
import java.util.Enumeration;

@WebListener
public class AppListener implements ServletContextListener {

    @Override
    public void contextInitialized(ServletContextEvent sce) {
        System.out.println("=== Smart IMS Application Started ===");
        sce.getServletContext().setAttribute("appName", "Smart Inventory Management System");
        sce.getServletContext().setAttribute("appVersion", "2.0");
    }

    @Override
    public void contextDestroyed(ServletContextEvent sce) {
        System.out.println("=== Smart IMS Application Shutting Down ===");
        Enumeration<Driver> drivers = DriverManager.getDrivers();
        while (drivers.hasMoreElements()) {
            Driver driver = drivers.nextElement();
            try {
                DriverManager.deregisterDriver(driver);
            } catch (SQLException e) {
                e.printStackTrace();
            }
        }
    }
}
