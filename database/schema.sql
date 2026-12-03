-- =====================================================
--  Library Management System - database schema
--  Running this file again drops and re-creates all tables.
-- =====================================================
USE library_db;
DROP TABLE IF EXISTS borrows;
DROP TABLE IF EXISTS books;
DROP TABLE IF EXISTS categories;
DROP TABLE IF EXISTS users;

CREATE TABLE users (
  id            INT AUTO_INCREMENT PRIMARY KEY,
  full_name     VARCHAR(100) NOT NULL,
  email         VARCHAR(120) NOT NULL UNIQUE,
  phone         VARCHAR(20),
  password_hash CHAR(64)     NOT NULL,
  salt          VARCHAR(32)  NOT NULL,
  role          ENUM('ADMIN','MEMBER') NOT NULL DEFAULT 'MEMBER',
  active        BOOLEAN NOT NULL DEFAULT TRUE,
  created_at    TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

CREATE TABLE categories (
  id   INT AUTO_INCREMENT PRIMARY KEY,
  name VARCHAR(60) NOT NULL UNIQUE
);

CREATE TABLE books (
  id               INT AUTO_INCREMENT PRIMARY KEY,
  title            VARCHAR(200) NOT NULL,
  author           VARCHAR(150) NOT NULL,
  isbn             VARCHAR(20)  NOT NULL UNIQUE,
  category_id      INT,
  publisher        VARCHAR(120),
  publish_year     INT,
  total_copies     INT NOT NULL DEFAULT 1,
  available_copies INT NOT NULL DEFAULT 1,
  created_at       TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
  FOREIGN KEY (category_id) REFERENCES categories(id),
  CHECK (available_copies >= 0 AND available_copies <= total_copies)
);

CREATE TABLE borrows (
  id          INT AUTO_INCREMENT PRIMARY KEY,
  user_id     INT NOT NULL,
  book_id     INT NOT NULL,
  issue_date  DATE NOT NULL,
  due_date    DATE NOT NULL,
  return_date DATE NULL,
  fine        DECIMAL(8,2) NOT NULL DEFAULT 0,
  status      ENUM('ISSUED','RETURNED') NOT NULL DEFAULT 'ISSUED',
  FOREIGN KEY (user_id) REFERENCES users(id),
  FOREIGN KEY (book_id) REFERENCES books(id)
);
