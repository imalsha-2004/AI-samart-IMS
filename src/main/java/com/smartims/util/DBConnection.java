package com.smartims.util;

import com.smartims.config.AppConstants;
import java.sql.Connection;
import java.sql.DriverManager;
import java.sql.SQLException;
import java.util.logging.Level;
import java.util.logging.Logger;

public class DBConnection {

    private static final Logger LOGGER = Logger.getLogger(DBConnection.class.getName());
    private static final ThreadLocal<Connection> threadLocalConnection = new ThreadLocal<>();
    private static boolean driverLoaded = false;

    static {
        loadDriver();
    }

    private static void loadDriver() {
        if (!driverLoaded) {
            try {
                Class.forName(AppConstants.DB_DRIVER);
                driverLoaded = true;
                LOGGER.info("MySQL JDBC Driver loaded successfully.");
            } catch (ClassNotFoundException e) {
                LOGGER.log(Level.SEVERE, "Failed to load MySQL JDBC Driver: " + AppConstants.DB_DRIVER, e);
                throw new RuntimeException("JDBC Driver not found", e);
            }
        }
    }

    public static Connection getConnection() throws SQLException {
        Connection conn = threadLocalConnection.get();
        if (conn == null || conn.isClosed()) {
            conn = createNewConnection();
            threadLocalConnection.set(conn);
        }
        return conn;
    }

    private static Connection createNewConnection() throws SQLException {
        Connection conn = DriverManager.getConnection(
            AppConstants.DB_URL,
            AppConstants.DB_USER,
            AppConstants.DB_PASSWORD
        );
        conn.setAutoCommit(true);
        return conn;
    }

    public static void closeConnection() {
        Connection conn = threadLocalConnection.get();
        if (conn != null) {
            try {
                if (!conn.isClosed()) {
                    conn.close();
                }
            } catch (SQLException e) {
                LOGGER.log(Level.WARNING, "Error closing database connection", e);
            } finally {
                threadLocalConnection.remove();
            }
        }
    }

    public static void rollback(Connection conn) {
        if (conn != null) {
            try {
                if (!conn.isClosed()) {
                    conn.rollback();
                }
            } catch (SQLException e) {
                LOGGER.log(Level.WARNING, "Error rolling back transaction", e);
            }
        }
    }

    public static void setTransactionMode(Connection conn, boolean autoCommit) {
        try {
            if (conn != null && !conn.isClosed()) {
                conn.setAutoCommit(autoCommit);
            }
        } catch (SQLException e) {
            LOGGER.log(Level.WARNING, "Error setting transaction mode", e);
        }
    }
}
