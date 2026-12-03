package com.library.dao;

import com.library.model.Category;
import com.library.util.DBConnection;

import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.sql.SQLException;
import java.util.ArrayList;
import java.util.List;

/**
 * All SQL for the "categories" table.
 */
public class CategoryDAO {

    /** All categories with how many books each one has. */
    public List<Category> getAll() throws SQLException {
        List<Category> list = new ArrayList<Category>();
        String sql = "SELECT c.id, c.name, COUNT(b.id) AS book_count "
                   + "FROM categories c LEFT JOIN books b ON b.category_id = c.id "
                   + "GROUP BY c.id, c.name ORDER BY c.name";
        try (Connection con = DBConnection.getConnection();
             PreparedStatement ps = con.prepareStatement(sql);
             ResultSet rs = ps.executeQuery()) {
            while (rs.next()) {
                Category category = new Category();
                category.setId(rs.getInt("id"));
                category.setName(rs.getString("name"));
                category.setBookCount(rs.getInt("book_count"));
                list.add(category);
            }
        }
        return list;
    }

    public boolean nameExists(String name) throws SQLException {
        String sql = "SELECT id FROM categories WHERE name = ?";
        try (Connection con = DBConnection.getConnection();
             PreparedStatement ps = con.prepareStatement(sql)) {
            ps.setString(1, name);
            try (ResultSet rs = ps.executeQuery()) {
                return rs.next();
            }
        }
    }

    public void add(String name) throws SQLException {
        String sql = "INSERT INTO categories (name) VALUES (?)";
        try (Connection con = DBConnection.getConnection();
             PreparedStatement ps = con.prepareStatement(sql)) {
            ps.setString(1, name);
            ps.executeUpdate();
        }
    }

    /** How many books use this category (we cannot delete it if this is more than 0). */
    public int countBooks(int categoryId) throws SQLException {
        String sql = "SELECT COUNT(*) FROM books WHERE category_id = ?";
        try (Connection con = DBConnection.getConnection();
             PreparedStatement ps = con.prepareStatement(sql)) {
            ps.setInt(1, categoryId);
            try (ResultSet rs = ps.executeQuery()) {
                rs.next();
                return rs.getInt(1);
            }
        }
    }

    public void delete(int categoryId) throws SQLException {
        String sql = "DELETE FROM categories WHERE id = ?";
        try (Connection con = DBConnection.getConnection();
             PreparedStatement ps = con.prepareStatement(sql)) {
            ps.setInt(1, categoryId);
            ps.executeUpdate();
        }
    }
}
