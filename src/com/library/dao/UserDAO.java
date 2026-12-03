package com.library.dao;

import com.library.model.User;
import com.library.util.DBConnection;
import com.library.util.PasswordUtil;

import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.sql.SQLException;
import java.util.ArrayList;
import java.util.List;

/**
 * All SQL for the "users" table.
 * Every query uses PreparedStatement (the ? marks) so it is safe from SQL injection.
 */
public class UserDAO {

    /** Copies the current ResultSet row into a User object. */
    private User readUser(ResultSet rs) throws SQLException {
        User user = new User();
        user.setId(rs.getInt("id"));
        user.setFullName(rs.getString("full_name"));
        user.setEmail(rs.getString("email"));
        user.setPhone(rs.getString("phone"));
        user.setPasswordHash(rs.getString("password_hash"));
        user.setSalt(rs.getString("salt"));
        user.setRole(rs.getString("role"));
        user.setActive(rs.getBoolean("active"));
        return user;
    }

    /** Finds a user by e-mail, or returns null. */
    public User findByEmail(String email) throws SQLException {
        String sql = "SELECT * FROM users WHERE email = ?";
        try (Connection con = DBConnection.getConnection();
             PreparedStatement ps = con.prepareStatement(sql)) {
            ps.setString(1, email);
            try (ResultSet rs = ps.executeQuery()) {
                if (rs.next()) {
                    return readUser(rs);
                }
            }
        }
        return null;
    }

    /** Finds a user by id, or returns null. */
    public User findById(int id) throws SQLException {
        String sql = "SELECT * FROM users WHERE id = ?";
        try (Connection con = DBConnection.getConnection();
             PreparedStatement ps = con.prepareStatement(sql)) {
            ps.setInt(1, id);
            try (ResultSet rs = ps.executeQuery()) {
                if (rs.next()) {
                    return readUser(rs);
                }
            }
        }
        return null;
    }

    /**
     * Checks e-mail and password.
     * Returns the User if both are correct, otherwise null.
     * (The servlet checks "active" separately so it can show a clear message.)
     */
    public User login(String email, String password) throws SQLException {
        User user = findByEmail(email);
        if (user == null) {
            return null;
        }
        if (PasswordUtil.checkPassword(password, user.getSalt(), user.getPasswordHash())) {
            return user;
        }
        return null;
    }

    public boolean emailExists(String email) throws SQLException {
        return findByEmail(email) != null;
    }

    /** Saves a new MEMBER with a fresh salt and hashed password. */
    public void register(String fullName, String email, String phone, String password) throws SQLException {
        String salt = PasswordUtil.generateSalt();
        String hash = PasswordUtil.hashPassword(salt, password);

        String sql = "INSERT INTO users (full_name, email, phone, password_hash, salt, role) "
                   + "VALUES (?, ?, ?, ?, ?, 'MEMBER')";
        try (Connection con = DBConnection.getConnection();
             PreparedStatement ps = con.prepareStatement(sql)) {
            ps.setString(1, fullName);
            ps.setString(2, email);
            ps.setString(3, phone);
            ps.setString(4, hash);
            ps.setString(5, salt);
            ps.executeUpdate();
        }
    }

    /** Saves a new password (new salt + new hash) for a user. */
    public void changePassword(int userId, String newPassword) throws SQLException {
        String salt = PasswordUtil.generateSalt();
        String hash = PasswordUtil.hashPassword(salt, newPassword);

        String sql = "UPDATE users SET password_hash = ?, salt = ? WHERE id = ?";
        try (Connection con = DBConnection.getConnection();
             PreparedStatement ps = con.prepareStatement(sql)) {
            ps.setString(1, hash);
            ps.setString(2, salt);
            ps.setInt(3, userId);
            ps.executeUpdate();
        }
    }

    /** All members, each with the number of books they hold right now. */
    public List<User> getAllMembers() throws SQLException {
        List<User> list = new ArrayList<User>();
        String sql = "SELECT u.*, "
                   + " (SELECT COUNT(*) FROM borrows b WHERE b.user_id = u.id AND b.status = 'ISSUED') AS borrow_count "
                   + "FROM users u WHERE u.role = 'MEMBER' ORDER BY u.full_name";
        try (Connection con = DBConnection.getConnection();
             PreparedStatement ps = con.prepareStatement(sql);
             ResultSet rs = ps.executeQuery()) {
            while (rs.next()) {
                User user = readUser(rs);
                user.setBorrowCount(rs.getInt("borrow_count"));
                list.add(user);
            }
        }
        return list;
    }

    /** Only active members (used in the "Issue book" drop-down). */
    public List<User> getActiveMembers() throws SQLException {
        List<User> list = new ArrayList<User>();
        String sql = "SELECT * FROM users WHERE role = 'MEMBER' AND active = TRUE ORDER BY full_name";
        try (Connection con = DBConnection.getConnection();
             PreparedStatement ps = con.prepareStatement(sql);
             ResultSet rs = ps.executeQuery()) {
            while (rs.next()) {
                list.add(readUser(rs));
            }
        }
        return list;
    }

    /** Active -> inactive, or inactive -> active (members only, never the admin). */
    public void toggleActive(int userId) throws SQLException {
        String sql = "UPDATE users SET active = NOT active WHERE id = ? AND role = 'MEMBER'";
        try (Connection con = DBConnection.getConnection();
             PreparedStatement ps = con.prepareStatement(sql)) {
            ps.setInt(1, userId);
            ps.executeUpdate();
        }
    }

    public int countMembers() throws SQLException {
        String sql = "SELECT COUNT(*) FROM users WHERE role = 'MEMBER'";
        try (Connection con = DBConnection.getConnection();
             PreparedStatement ps = con.prepareStatement(sql);
             ResultSet rs = ps.executeQuery()) {
            rs.next();
            return rs.getInt(1);
        }
    }
}
