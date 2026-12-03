package com.library.dao;

import com.library.model.Borrow;
import com.library.util.DBConnection;

import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.sql.SQLException;
import java.util.ArrayList;
import java.util.List;

/**
 * All SQL for the "borrows" table: issue, return, lists and counts.
 * Issue and return each change TWO tables, so they use a JDBC transaction.
 */
public class BorrowDAO {

    public static final int LOAN_DAYS = 14;        // a book is lent for 14 days
    public static final int FINE_PER_DAY = 5;      // 5 BDT for each late day
    public static final int MAX_BOOKS = 3;         // a member can hold 3 books at once

    // Joins users and books to get the member name and book title.
    // late_days = how many days after the due date (0 if not late).
    private static final String SELECT_BORROWS =
            "SELECT br.*, u.full_name, bk.title, "
          + " GREATEST(DATEDIFF(CURDATE(), br.due_date), 0) AS late_days "
          + "FROM borrows br "
          + "JOIN users u ON br.user_id = u.id "
          + "JOIN books bk ON br.book_id = bk.id ";

    /** Copies the current ResultSet row into a Borrow object. */
    private Borrow readBorrow(ResultSet rs) throws SQLException {
        Borrow borrow = new Borrow();
        borrow.setId(rs.getInt("id"));
        borrow.setUserId(rs.getInt("user_id"));
        borrow.setUserName(rs.getString("full_name"));
        borrow.setBookId(rs.getInt("book_id"));
        borrow.setBookTitle(rs.getString("title"));
        borrow.setIssueDate(rs.getDate("issue_date"));
        borrow.setDueDate(rs.getDate("due_date"));
        borrow.setReturnDate(rs.getDate("return_date"));
        borrow.setFine(rs.getDouble("fine"));
        borrow.setStatus(rs.getString("status"));

        int lateDays = rs.getInt("late_days");
        if ("ISSUED".equals(borrow.getStatus()) && lateDays > 0) {
            borrow.setOverdue(true);
            borrow.setLateDays(lateDays);
        }
        return borrow;
    }

    /** Reads every row of a query that has one ? = user id (or no ? when userId is 0). */
    private List<Borrow> getList(String sql, int userId) throws SQLException {
        List<Borrow> list = new ArrayList<Borrow>();
        try (Connection con = DBConnection.getConnection();
             PreparedStatement ps = con.prepareStatement(sql)) {
            if (userId > 0) {
                ps.setInt(1, userId);
            }
            try (ResultSet rs = ps.executeQuery()) {
                while (rs.next()) {
                    list.add(readBorrow(rs));
                }
            }
        }
        return list;
    }

    /** All books that are out right now (admin page). */
    public List<Borrow> getAllActive() throws SQLException {
        return getList(SELECT_BORROWS + "WHERE br.status = 'ISSUED' ORDER BY br.due_date", 0);
    }

    /** Books one member has right now. */
    public List<Borrow> getActiveByUser(int userId) throws SQLException {
        return getList(SELECT_BORROWS + "WHERE br.status = 'ISSUED' AND br.user_id = ? ORDER BY br.due_date", userId);
    }

    /** Books one member has already returned. */
    public List<Borrow> getHistoryByUser(int userId) throws SQLException {
        return getList(SELECT_BORROWS + "WHERE br.status = 'RETURNED' AND br.user_id = ? ORDER BY br.return_date DESC", userId);
    }

    /**
     * ISSUE A BOOK (one transaction):
     *   1. take one copy off the shelf (only if a copy is available)
     *   2. insert the borrow row
     * If anything fails we roll back, so the two tables always agree.
     * Returns true if the book was issued.
     */
    public boolean issueBook(int userId, int bookId) throws SQLException {
        String takeCopy = "UPDATE books SET available_copies = available_copies - 1 "
                        + "WHERE id = ? AND available_copies > 0";
        String addBorrow = "INSERT INTO borrows (user_id, book_id, issue_date, due_date, status) "
                         + "VALUES (?, ?, CURDATE(), CURDATE() + INTERVAL " + LOAN_DAYS + " DAY, 'ISSUED')";

        try (Connection con = DBConnection.getConnection()) {
            con.setAutoCommit(false);   // start the transaction
            try (PreparedStatement ps1 = con.prepareStatement(takeCopy);
                 PreparedStatement ps2 = con.prepareStatement(addBorrow)) {

                ps1.setInt(1, bookId);
                int changed = ps1.executeUpdate();
                if (changed == 0) {          // no copy left
                    con.rollback();
                    return false;
                }

                ps2.setInt(1, userId);
                ps2.setInt(2, bookId);
                ps2.executeUpdate();

                con.commit();               // both steps worked -> save
                return true;
            } catch (SQLException e) {
                con.rollback();             // something failed -> undo everything
                throw e;
            }
        }
    }

    /**
     * RETURN A BOOK (one transaction):
     *   1. read the borrow row and how many days late it is
     *   2. mark it RETURNED with today's date and the fine
     *   3. put one copy back on the shelf
     * Returns the fine in BDT, or -1 if the borrow was not found / already returned.
     */
    public double returnBook(int borrowId) throws SQLException {
        String findBorrow = "SELECT book_id, GREATEST(DATEDIFF(CURDATE(), due_date), 0) AS late_days "
                          + "FROM borrows WHERE id = ? AND status = 'ISSUED' FOR UPDATE";
        String closeBorrow = "UPDATE borrows SET return_date = CURDATE(), fine = ?, status = 'RETURNED' WHERE id = ?";
        String giveCopy = "UPDATE books SET available_copies = available_copies + 1 WHERE id = ?";

        try (Connection con = DBConnection.getConnection()) {
            con.setAutoCommit(false);
            try (PreparedStatement ps1 = con.prepareStatement(findBorrow);
                 PreparedStatement ps2 = con.prepareStatement(closeBorrow);
                 PreparedStatement ps3 = con.prepareStatement(giveCopy)) {

                ps1.setInt(1, borrowId);
                int bookId;
                int lateDays;
                try (ResultSet rs = ps1.executeQuery()) {
                    if (!rs.next()) {
                        con.rollback();
                        return -1;
                    }
                    bookId = rs.getInt("book_id");
                    lateDays = rs.getInt("late_days");
                }

                double fine = lateDays * FINE_PER_DAY;

                ps2.setDouble(1, fine);
                ps2.setInt(2, borrowId);
                ps2.executeUpdate();

                ps3.setInt(1, bookId);
                ps3.executeUpdate();

                con.commit();
                return fine;
            } catch (SQLException e) {
                con.rollback();
                throw e;
            }
        }
    }

    // ---------- counts for the dashboards ----------

    /** Number of books a member holds right now (used for the 3-book limit). */
    public int countActiveByUser(int userId) throws SQLException {
        return getNumber("SELECT COUNT(*) FROM borrows WHERE status = 'ISSUED' AND user_id = ?", userId);
    }

    public int countOverdueByUser(int userId) throws SQLException {
        return getNumber("SELECT COUNT(*) FROM borrows WHERE status = 'ISSUED' AND due_date < CURDATE() AND user_id = ?", userId);
    }

    public int countIssued() throws SQLException {
        return getNumber("SELECT COUNT(*) FROM borrows WHERE status = 'ISSUED'", 0);
    }

    public int countOverdue() throws SQLException {
        return getNumber("SELECT COUNT(*) FROM borrows WHERE status = 'ISSUED' AND due_date < CURDATE()", 0);
    }

    /**
     * Unpaid fine of a member =
     *   fines already charged on returned books
     * + the fine that is growing on books that are overdue right now.
     */
    public double totalFineByUser(int userId) throws SQLException {
        String sql = "SELECT COALESCE(SUM(CASE WHEN status = 'RETURNED' THEN fine "
                   + " ELSE GREATEST(DATEDIFF(CURDATE(), due_date), 0) * " + FINE_PER_DAY + " END), 0) "
                   + "FROM borrows WHERE user_id = ?";
        try (Connection con = DBConnection.getConnection();
             PreparedStatement ps = con.prepareStatement(sql)) {
            ps.setInt(1, userId);
            try (ResultSet rs = ps.executeQuery()) {
                rs.next();
                return rs.getDouble(1);
            }
        }
    }

    /** Runs a COUNT query. If userId > 0 it is put into the one ? of the query. */
    private int getNumber(String sql, int userId) throws SQLException {
        try (Connection con = DBConnection.getConnection();
             PreparedStatement ps = con.prepareStatement(sql)) {
            if (userId > 0) {
                ps.setInt(1, userId);
            }
            try (ResultSet rs = ps.executeQuery()) {
                rs.next();
                return rs.getInt(1);
            }
        }
    }
}
