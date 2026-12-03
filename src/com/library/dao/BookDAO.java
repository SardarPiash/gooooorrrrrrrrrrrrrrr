package com.library.dao;

import com.library.model.Book;
import com.library.util.DBConnection;

import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.sql.SQLException;
import java.util.ArrayList;
import java.util.List;

/**
 * All SQL for the "books" table.
 */
public class BookDAO {

    // Every book query joins categories so we also get the category name.
    private static final String SELECT_BOOKS =
            "SELECT b.*, c.name AS category_name FROM books b "
          + "LEFT JOIN categories c ON b.category_id = c.id ";

    /** Copies the current ResultSet row into a Book object. */
    private Book readBook(ResultSet rs) throws SQLException {
        Book book = new Book();
        book.setId(rs.getInt("id"));
        book.setTitle(rs.getString("title"));
        book.setAuthor(rs.getString("author"));
        book.setIsbn(rs.getString("isbn"));
        book.setCategoryId(rs.getInt("category_id"));
        book.setCategoryName(rs.getString("category_name"));
        book.setPublisher(rs.getString("publisher"));
        book.setPublishYear(rs.getInt("publish_year"));
        book.setTotalCopies(rs.getInt("total_copies"));
        book.setAvailableCopies(rs.getInt("available_copies"));
        return book;
    }

    public List<Book> getAll() throws SQLException {
        List<Book> list = new ArrayList<Book>();
        String sql = SELECT_BOOKS + "ORDER BY b.id";
        try (Connection con = DBConnection.getConnection();
             PreparedStatement ps = con.prepareStatement(sql);
             ResultSet rs = ps.executeQuery()) {
            while (rs.next()) {
                list.add(readBook(rs));
            }
        }
        return list;
    }

    /** Books that have at least 1 copy on the shelf (for the "Issue book" form). */
    public List<Book> getAvailableBooks() throws SQLException {
        List<Book> list = new ArrayList<Book>();
        String sql = SELECT_BOOKS + "WHERE b.available_copies > 0 ORDER BY b.title";
        try (Connection con = DBConnection.getConnection();
             PreparedStatement ps = con.prepareStatement(sql);
             ResultSet rs = ps.executeQuery()) {
            while (rs.next()) {
                list.add(readBook(rs));
            }
        }
        return list;
    }

    /**
     * Search by title, author or ISBN with LIKE.
     * categoryId = 0 means "all categories".
     * The keyword is passed with setString, never added to the SQL text.
     */
    public List<Book> search(String keyword, int categoryId) throws SQLException {
        List<Book> list = new ArrayList<Book>();
        String sql = SELECT_BOOKS + "WHERE (b.title LIKE ? OR b.author LIKE ? OR b.isbn LIKE ?)";
        if (categoryId > 0) {
            sql = sql + " AND b.category_id = ?";
        }
        sql = sql + " ORDER BY b.title";

        String pattern = "%" + keyword + "%";
        try (Connection con = DBConnection.getConnection();
             PreparedStatement ps = con.prepareStatement(sql)) {
            ps.setString(1, pattern);
            ps.setString(2, pattern);
            ps.setString(3, pattern);
            if (categoryId > 0) {
                ps.setInt(4, categoryId);
            }
            try (ResultSet rs = ps.executeQuery()) {
                while (rs.next()) {
                    list.add(readBook(rs));
                }
            }
        }
        return list;
    }

    public Book findById(int id) throws SQLException {
        String sql = SELECT_BOOKS + "WHERE b.id = ?";
        try (Connection con = DBConnection.getConnection();
             PreparedStatement ps = con.prepareStatement(sql)) {
            ps.setInt(1, id);
            try (ResultSet rs = ps.executeQuery()) {
                if (rs.next()) {
                    return readBook(rs);
                }
            }
        }
        return null;
    }

    /** true if another book (not the one with excludeId) already uses this ISBN. */
    public boolean isbnExists(String isbn, int excludeId) throws SQLException {
        String sql = "SELECT id FROM books WHERE isbn = ? AND id <> ?";
        try (Connection con = DBConnection.getConnection();
             PreparedStatement ps = con.prepareStatement(sql)) {
            ps.setString(1, isbn);
            ps.setInt(2, excludeId);
            try (ResultSet rs = ps.executeQuery()) {
                return rs.next();
            }
        }
    }

    /** New book: all copies are available at the start. */
    public void add(Book book) throws SQLException {
        String sql = "INSERT INTO books (title, author, isbn, category_id, publisher, publish_year, "
                   + "total_copies, available_copies) VALUES (?, ?, ?, ?, ?, ?, ?, ?)";
        try (Connection con = DBConnection.getConnection();
             PreparedStatement ps = con.prepareStatement(sql)) {
            ps.setString(1, book.getTitle());
            ps.setString(2, book.getAuthor());
            ps.setString(3, book.getIsbn());
            ps.setInt(4, book.getCategoryId());
            ps.setString(5, book.getPublisher());
            ps.setInt(6, book.getPublishYear());
            ps.setInt(7, book.getTotalCopies());
            ps.setInt(8, book.getTotalCopies());
            ps.executeUpdate();
        }
    }

    /** Updates a book. The servlet works out the new available_copies before calling this. */
    public void update(Book book) throws SQLException {
        String sql = "UPDATE books SET title = ?, author = ?, isbn = ?, category_id = ?, publisher = ?, "
                   + "publish_year = ?, total_copies = ?, available_copies = ? WHERE id = ?";
        try (Connection con = DBConnection.getConnection();
             PreparedStatement ps = con.prepareStatement(sql)) {
            ps.setString(1, book.getTitle());
            ps.setString(2, book.getAuthor());
            ps.setString(3, book.getIsbn());
            ps.setInt(4, book.getCategoryId());
            ps.setString(5, book.getPublisher());
            ps.setInt(6, book.getPublishYear());
            ps.setInt(7, book.getTotalCopies());
            ps.setInt(8, book.getAvailableCopies());
            ps.setInt(9, book.getId());
            ps.executeUpdate();
        }
    }

    /**
     * Deletes a book. The servlet already checked that no copy is borrowed.
     * Old RETURNED borrow rows point to this book (foreign key), so we remove
     * them first. Both deletes run in ONE transaction.
     */
    public void delete(int bookId) throws SQLException {
        try (Connection con = DBConnection.getConnection()) {
            con.setAutoCommit(false);
            try (PreparedStatement ps1 = con.prepareStatement("DELETE FROM borrows WHERE book_id = ? AND status = 'RETURNED'");
                 PreparedStatement ps2 = con.prepareStatement("DELETE FROM books WHERE id = ?")) {
                ps1.setInt(1, bookId);
                ps1.executeUpdate();
                ps2.setInt(1, bookId);
                ps2.executeUpdate();
                con.commit();
            } catch (SQLException e) {
                con.rollback();
                throw e;
            }
        }
    }

    // ---------- numbers for the admin dashboard ----------

    public int countTitles() throws SQLException {
        return getNumber("SELECT COUNT(*) FROM books");
    }

    public int sumTotalCopies() throws SQLException {
        return getNumber("SELECT COALESCE(SUM(total_copies), 0) FROM books");
    }

    public int sumAvailableCopies() throws SQLException {
        return getNumber("SELECT COALESCE(SUM(available_copies), 0) FROM books");
    }

    /** Runs a query that returns one number (no user input in it). */
    private int getNumber(String sql) throws SQLException {
        try (Connection con = DBConnection.getConnection();
             PreparedStatement ps = con.prepareStatement(sql);
             ResultSet rs = ps.executeQuery()) {
            rs.next();
            return rs.getInt(1);
        }
    }
}
