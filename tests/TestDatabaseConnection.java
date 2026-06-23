// Test file for database connectivity
// Place in src/test/java/com/smartims/

package com.smartims;

import com.smartims.util.DBConnection;
import java.sql.Connection;

public class TestDatabaseConnection {
    public static void main(String[] args) {
        System.out.println("Testing database connection...");
        try {
            Connection conn = DBConnection.getConnection();
            if (conn != null) {
                System.out.println("SUCCESS: Database connected successfully!");
                System.out.println("Database: " + conn.getCatalog());
                conn.close();
            } else {
                System.out.println("FAILED: Connection returned null");
            }
        } catch (Exception e) {
            System.out.println("FAILED: " + e.getMessage());
            e.printStackTrace();
        }
    }
}
