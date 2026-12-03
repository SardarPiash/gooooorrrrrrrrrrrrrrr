package com.library.util;

import java.io.InputStream;
import java.sql.Connection;
import java.sql.DriverManager;
import java.sql.SQLException;
import java.util.Properties;

/**
 * Gives a new database connection to the DAO classes.
 * The URL, user and password are read ONE time from db.properties
 * (the file is inside WEB-INF/classes, so it is on the classpath).
 */
public class DBConnection {

    private static String url;
    private static String user;
    private static String password;

    // A static block runs only once, when the class is first used.
    static {
        try {
            // 1. Load the MySQL JDBC driver class
            Class.forName("com.mysql.cj.jdbc.Driver");

            // 2. Read db.properties from the classpath
            Properties props = new Properties();
            InputStream in = DBConnection.class.getClassLoader().getResourceAsStream("db.properties");
            if (in == null) {
                throw new RuntimeException("db.properties not found in WEB-INF/classes");
            }
            props.load(in);
            in.close();

            url = props.getProperty("db.url");
            user = props.getProperty("db.user");
            password = props.getProperty("db.password");
        } catch (Exception e) {
            throw new RuntimeException("Could not load database settings: " + e.getMessage(), e);
        }
    }

    /** Opens and returns a new connection. The caller must close it (try-with-resources). */
    public static Connection getConnection() throws SQLException {
        return DriverManager.getConnection(url, user, password);
    }
}
