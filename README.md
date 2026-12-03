# Library Management System

A university project: a small web application for a library, built with **plain Java, Servlets, JSP and JDBC** on **MySQL** and **Apache Tomcat**. There are no frameworks: no Spring, no Hibernate, no Maven. Every class is short and does one job.

- **Admin (librarian):** manages books, categories and members, and issues and returns books.
- **Member (student):** searches the catalogue and sees their own borrowed books, due dates and fines.

---

## 1. Features

| # | Feature | Who |
|---|---|---|
| FR1 | Register (server-side validation, unique e-mail, password ≥ 6 chars) | everyone |
| FR2 | Login; the user is saved in the `HttpSession` and sent to the dashboard for their role | everyone |
| FR3 | Logout (session invalidated, "Logged out" message) | everyone |
| FR4 | `AuthFilter` (must be logged in) and `AdminFilter` (`/admin/*` only for ADMIN) | – |
| FR5 | Passwords stored as `SHA-256(salt + password)` with a random 16-char salt | – |
| FR6-7 | Book list, add, edit and delete (unique ISBN, copies ≥ 1, valid year, no delete while borrowed) | admin |
| FR8 | Categories: add, list and delete (no delete while it has books) | admin |
| FR9 | Search by title, author or ISBN plus a category filter | everyone |
| FR10 | Issue a book: one transaction, due in 14 days, max 3 books per member | admin |
| FR11 | Return a book: one transaction, fine = 5 BDT per late day | admin |
| FR12 | All current borrows, overdue rows in red | admin |
| FR13 | Member dashboard: borrowed now, overdue, total unpaid fine | member |
| FR14 | My Books: current books (overdue in red) and history | member |
| FR16 | Admin dashboard: 6 statistic cards | admin |
| FR17 | Member list with activate / deactivate (deactivated members cannot log in) | admin |
| FR18 | Profile and change password (old password required) | everyone |

## 2. Tech stack

| Part | Used |
|---|---|
| Language | Java 21 (Eclipse Temurin) |
| Web | Jakarta Servlets + JSP + JSTL 3.0 (`jakarta.*` packages) |
| Server | Apache Tomcat 10.1 |
| Database | MySQL 8.4 LTS (ZIP version, runs without being installed as a service) |
| DB access | Plain JDBC: `DriverManager`, `PreparedStatement`, `ResultSet` |
| Build | `build.bat` (just `javac` + `xcopy`) |
| UI | HTML + one CSS file |

## 3. Database (ER diagram)

```mermaid
erDiagram
    USERS      ||--o{ BORROWS : "borrows"
    BOOKS      ||--o{ BORROWS : "is borrowed in"
    CATEGORIES ||--o{ BOOKS   : "contains"

    USERS {
        int id PK
        varchar full_name
        varchar email UK
        varchar phone
        char password_hash
        varchar salt
        enum role "ADMIN / MEMBER"
        boolean active
    }
    CATEGORIES {
        int id PK
        varchar name UK
    }
    BOOKS {
        int id PK
        varchar title
        varchar author
        varchar isbn UK
        int category_id FK
        varchar publisher
        int publish_year
        int total_copies
        int available_copies
    }
    BORROWS {
        int id PK
        int user_id FK
        int book_id FK
        date issue_date
        date due_date
        date return_date
        decimal fine
        enum status "ISSUED / RETURNED"
    }
```

The same diagram as text:

```
users (1) ────< borrows >──── (1) books >──── (1) categories
```

## 4. Folder structure

```
C:\dev\library-management-system\
├── README.md
├── build.bat              compile + deploy to Tomcat
├── run.bat                start MySQL + Tomcat, open the browser
├── stop.bat               stop Tomcat + MySQL
├── scripts\
│   ├── setup-env.ps1      installs JDK, MySQL, Tomcat and the jars (re-runnable)
│   └── init-db.bat        creates the tables and loads the sample data
├── database\
│   ├── schema.sql         CREATE TABLE statements
│   └── seed.sql           sample users, categories, books and borrows
├── lib\                   downloaded jars (original copies)
├── src\
│   ├── db.properties      database URL / user / password
│   └── com\library\
│       ├── util\          DBConnection, PasswordUtil, Validator
│       ├── model\         User, Book, Category, Borrow   (plain Java objects)
│       ├── dao\           UserDAO, BookDAO, CategoryDAO, BorrowDAO   (all SQL lives here)
│       ├── filter\        AuthFilter, AdminFilter
│       └── servlet\       one servlet per page (the controllers)
└── web\                   everything that is copied to Tomcat
    ├── index.jsp, login.jsp, register.jsp
    ├── css\style.css
    └── WEB-INF\
        ├── web.xml        welcome page, error pages, session timeout
        ├── lib\           mysql-connector-j + JSTL jars
        ├── classes\       compiled .class files + db.properties (made by build.bat)
        └── views\         JSP pages (inside WEB-INF so they can't be opened directly)
```

### How a request flows (MVC)

```
Browser ──> Filter (logged in? admin?) ──> Servlet (controller)
                                              │ calls
                                              ▼
                                            DAO ──JDBC──> MySQL
                                              │ returns model objects
                                              ▼
            Browser <── HTML <── JSP (view) <─ request.setAttribute(...) + forward
```

After a form is submitted (POST), the servlet **redirects** (Post/Redirect/Get) and puts a one-time "flash" message in the session. `header.jsp` shows the message once and then removes it.

## 5. Quick start: one command

```bat
start.bat
```

You can also just double-click it. It runs `scripts\auto-setup.ps1`, which:

1. Checks what is already installed and **skips** anything that is ready.
2. Installs whatever is missing, with fallbacks:
   - **JDK:** winget first. Windows shows a permission popup; click **Yes**, and the script waits up to 5 minutes. If that fails, it downloads a ZIP (Adoptium, then Microsoft).
   - **VC++ runtime:** winget first, then the direct installer.
   - **MySQL / Tomcat / jars:** ZIP downloads from 2–3 mirrors. Each mirror is tried with curl, BITS and WebClient, twice each.
3. Starts MySQL and creates the database and user. It loads the tables and sample data **only on the first run**.
4. Builds the project, starts Tomcat and opens the browser.

If a step fails, the script writes the error to `logs\auto-setup.log` and **keeps going**. A summary at the end shows which steps passed and which failed.

## 5b. First-time setup (manual way)

Open **PowerShell** and run:

```powershell
# 0. only if scripts are blocked
Set-ExecutionPolicy -Scope CurrentUser -ExecutionPolicy RemoteSigned -Force

cd C:\dev\library-management-system

# 1. install JDK 21, MySQL 8.4, Tomcat 10.1 and the jars into C:\dev\tools
#    it also creates the database "library_db" and the user libuser / lib123
powershell -ExecutionPolicy Bypass -File scripts\setup-env.ps1
```

**Open a new terminal** so that `JAVA_HOME` and `CATALINA_HOME` are loaded, then:

```bat
cd C:\dev\library-management-system
scripts\init-db.bat      :: 2. tables + sample data
build.bat                :: 3. compile + deploy
run.bat                  :: 4. start everything and open the browser
```

The app runs at **http://localhost:8080/library**.

To stop everything: `stop.bat`.

> The setup script downloads the Temurin **ZIP** instead of using `winget`, so it never needs admin rights or a UAC prompt. `winget` is only used for the VC++ runtime if it is missing.

## 6. Default logins

| Role | E-mail | Password | Note |
|---|---|---|---|
| Admin | admin@library.com | admin123 | |
| Member | rahim@student.com | member123 | has 2 books (1 overdue) |
| Member | karim@student.com | member123 | 1 overdue book, 30 BDT old fine |
| Member | nusrat@student.com | member123 | |
| Member | fatema@student.com | member123 | **deactivated** (login is refused) |

Database: `library_db`, app user `libuser` / `lib123`, MySQL root password `root123`.

### Hidden help page (Bangla)

**http://localhost:8080/library/lms-help-x7q9k2m4.html** is a guide in Bangla. It lists all the logins and explains every feature and how it works. It needs **no login**: `AuthFilter` allows only this exact path. The name is deliberately hard to guess, and nothing in the app links to it. The file is `web/lms-help-x7q9k2m4.html`.

## 7. Reset the database

```bat
scripts\init-db.bat
```

This drops all 4 tables, creates them again and reloads the sample data. Overdue dates are calculated from today (`CURDATE()`), so the demo always has overdue books.

## 8. Ports

| Service | Port |
|---|---|
| MySQL | 3306 |
| Tomcat | 8080 |

## 9. Troubleshooting

| Problem | Fix |
|---|---|
| **Port 8080 busy** | Edit `C:\dev\tools\tomcat\conf\server.xml` and change `port="8080"` to `8081`, then use http://localhost:8081/library (also change the port in `run.bat`). |
| **Port 3306 busy** | Change `port=3306` to `3307` in `C:\dev\tools\mysql\my.ini` (both sections), in `src\db.properties` and in `run.bat`, then run `build.bat` again. |
| **`JAVA_HOME is not set`** | Run `scripts\setup-env.ps1`, then **open a new terminal**. Check with `echo %JAVA_HOME%`. |
| **MySQL does not start** | Look at the newest `C:\dev\tools\mysql\data\*.err` file. A common cause is another MySQL already running. |
| **`package javax.servlet does not exist`** | Tomcat 10 uses **`jakarta.servlet`**. Every import must start with `jakarta.`, not `javax.` |
| **Page shows "Something went wrong"** | Read `C:\dev\tools\tomcat\logs\localhost.<date>.log` for the full error. |
| **Changes don't show after `build.bat`** | `build.bat` touches `WEB-INF/web.xml`, which makes a running Tomcat reload the app in about 10 s. If it still shows old code, run `stop.bat` and then `run.bat`. |
| **Login always fails after a DB reset** | Run `scripts\init-db.bat` again; it restores the default passwords. |

---

## 10. How JDBC is used in this project (viva notes)

JDBC is the standard Java API for talking to a database. The MySQL driver (`mysql-connector-j.jar` in `WEB-INF/lib`) implements it.

### 10.1 `DBConnection`: getting a connection

```java
static {
    Class.forName("com.mysql.cj.jdbc.Driver");        // load the driver once
    props.load(...getResourceAsStream("db.properties")); // read URL/user/password once
}
public static Connection getConnection() throws SQLException {
    return DriverManager.getConnection(url, user, password);
}
```

- The **static block** runs one time, when the class is first used.
- The credentials live in `WEB-INF/classes/db.properties`, **not in the code**.
- Every DAO method opens its own connection and closes it with **try-with-resources**:

```java
try (Connection con = DBConnection.getConnection();
     PreparedStatement ps = con.prepareStatement(sql)) {
    ...
}   // con and ps are closed here automatically, even if an exception happens
```

### 10.2 `PreparedStatement`: safe SQL

User input is **never** added to the SQL text. We put `?` in the SQL and fill it with `setString` or `setInt`:

```java
String sql = "SELECT * FROM users WHERE email = ?";
PreparedStatement ps = con.prepareStatement(sql);
ps.setString(1, email);
```

The driver sends the value separately from the SQL, so input like `' OR '1'='1` is treated as plain text and **SQL injection is impossible**. The search page uses `LIKE ?` with `"%" + keyword + "%"` as the value.

### 10.3 `ResultSet`: reading rows

```java
try (ResultSet rs = ps.executeQuery()) {
    while (rs.next()) {                 // move to the next row
        Book book = new Book();
        book.setTitle(rs.getString("title"));
        book.setTotalCopies(rs.getInt("total_copies"));
        list.add(book);
    }
}
```

- `executeQuery()` is for SELECT and returns a `ResultSet`.
- `executeUpdate()` is for INSERT, UPDATE and DELETE and returns the number of rows changed.

### 10.4 Transactions: issue and return (`BorrowDAO`)

Issuing a book changes **two tables**: insert into `borrows` **and** decrease `books.available_copies`. Both must happen, or neither.

```java
con.setAutoCommit(false);            // 1. start a transaction
try {
    // UPDATE books SET available_copies = available_copies - 1
    //        WHERE id = ? AND available_copies > 0
    if (ps1.executeUpdate() == 0) {  //    no copy left -> cancel
        con.rollback();
        return false;
    }
    // INSERT INTO borrows (...) VALUES (?, ?, CURDATE(), CURDATE() + INTERVAL 14 DAY, 'ISSUED')
    ps2.executeUpdate();
    con.commit();                    // 2. both worked -> save permanently
} catch (SQLException e) {
    con.rollback();                  // 3. something failed -> undo everything
    throw e;
}
```

Returning a book works the same way in three steps:
1. `SELECT ... FOR UPDATE` reads the borrow and its late days (`DATEDIFF(CURDATE(), due_date)`). `FOR UPDATE` locks the row so it can't be returned twice at the same moment.
2. `UPDATE borrows SET return_date = CURDATE(), fine = ?, status = 'RETURNED'`, where **fine = late days × 5 BDT**.
3. `UPDATE books SET available_copies = available_copies + 1`.

Then `commit()`, or `rollback()` on any error.

### 10.5 Password hashing (`PasswordUtil`)

```
salt = 16 random letters/digits        (SecureRandom)
hash = SHA-256(salt + password) → 64 hex characters (MessageDigest)
```

Only `salt` and `password_hash` are stored. To log in, we hash the typed password with the saved salt and compare. MySQL's `SHA2(CONCAT(salt, password), 256)` gives the same result, which is how `seed.sql` creates users.
