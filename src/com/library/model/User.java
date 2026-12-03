package com.library.model;

/**
 * One row of the "users" table.
 * passwordHash and salt are only used inside UserDAO for login checks;
 * they are set to null before the User is put in the session.
 */
public class User {

    private int id;
    private String fullName;
    private String email;
    private String phone;
    private String passwordHash;
    private String salt;
    private String role;        // "ADMIN" or "MEMBER"
    private boolean active;
    private int borrowCount;    // books this member has right now (for the member list)

    public int getId() { return id; }
    public void setId(int id) { this.id = id; }

    public String getFullName() { return fullName; }
    public void setFullName(String fullName) { this.fullName = fullName; }

    public String getEmail() { return email; }
    public void setEmail(String email) { this.email = email; }

    public String getPhone() { return phone; }
    public void setPhone(String phone) { this.phone = phone; }

    public String getPasswordHash() { return passwordHash; }
    public void setPasswordHash(String passwordHash) { this.passwordHash = passwordHash; }

    public String getSalt() { return salt; }
    public void setSalt(String salt) { this.salt = salt; }

    public String getRole() { return role; }
    public void setRole(String role) { this.role = role; }

    public boolean isActive() { return active; }
    public void setActive(boolean active) { this.active = active; }

    public int getBorrowCount() { return borrowCount; }
    public void setBorrowCount(int borrowCount) { this.borrowCount = borrowCount; }

    /** handy for JSP: ${user.admin} */
    public boolean isAdmin() {
        return "ADMIN".equals(role);
    }
}
