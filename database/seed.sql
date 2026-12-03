-- =====================================================
--  Library Management System - sample data
--  Passwords are hashed exactly like PasswordUtil.java:
--  SHA-256( salt + password ) stored as a 64 char hex string.
--    admin@library.com  -> admin123
--    all members        -> member123
-- =====================================================
USE library_db;

-- ---------- Users (1 admin + 4 members) ----------
INSERT INTO users (full_name, email, phone, salt, password_hash, role, active) VALUES
('System Admin',  'admin@library.com',  '01700000000', 'a1b2c3d4e5f6g7h8', SHA2(CONCAT('a1b2c3d4e5f6g7h8','admin123'),256),  'ADMIN',  TRUE),
('Rahim Uddin',   'rahim@student.com',  '01711111111', 'Rh7kP2xQ9mL4tW8z', SHA2(CONCAT('Rh7kP2xQ9mL4tW8z','member123'),256), 'MEMBER', TRUE),
('Karim Hossain', 'karim@student.com',  '01722222222', 'Kd3nB8vF1sJ6yC5e', SHA2(CONCAT('Kd3nB8vF1sJ6yC5e','member123'),256), 'MEMBER', TRUE),
('Nusrat Jahan',  'nusrat@student.com', '01733333333', 'Nq9wE4rT7uI2oP6a', SHA2(CONCAT('Nq9wE4rT7uI2oP6a','member123'),256), 'MEMBER', TRUE),
('Fatema Akter',  'fatema@student.com', '01744444444', 'Fz5xC1vB3nM8kJ2h', SHA2(CONCAT('Fz5xC1vB3nM8kJ2h','member123'),256), 'MEMBER', FALSE);

-- ---------- Categories (6) ----------
INSERT INTO categories (name) VALUES
('Computer Science'), ('Mathematics'), ('Literature'), ('Science'), ('History'), ('Business');

-- ---------- Books (22) ----------
-- available_copies = total_copies minus the ISSUED borrows below
INSERT INTO books (title, author, isbn, category_id, publisher, publish_year, total_copies, available_copies) VALUES
('Clean Code',                               'Robert C. Martin',             '9780132350884', 1, 'Prentice Hall',             2008, 3, 2),
('Introduction to Algorithms',               'Thomas H. Cormen',             '9780262033848', 1, 'MIT Press',                 2009, 4, 3),
('Database System Concepts',                 'Abraham Silberschatz',         '9780078022159', 1, 'McGraw-Hill',               2019, 3, 2),
('Head First Java',                          'Kathy Sierra',                 '9780596009205', 1, 'O''Reilly Media',           2005, 5, 4),
('Computer Networking: A Top-Down Approach', 'James F. Kurose',              '9780133594140', 1, 'Pearson',                   2016, 2, 2),
('Operating System Concepts',                'Abraham Silberschatz',         '9781118063330', 1, 'Wiley',                     2012, 3, 3),
('Calculus: Early Transcendentals',          'James Stewart',                '9781285741550', 2, 'Cengage Learning',          2015, 4, 4),
('Linear Algebra and Its Applications',      'David C. Lay',                 '9780321982384', 2, 'Pearson',                   2015, 2, 2),
('Discrete Mathematics and Its Applications','Kenneth H. Rosen',             '9780073383095', 2, 'McGraw-Hill',               2011, 3, 3),
('Pather Panchali',                          'Bibhutibhushan Bandyopadhyay', '9788172235215', 3, 'Mitra & Ghosh',             1929, 2, 2),
('Gitanjali',                                'Rabindranath Tagore',          '9788171670581', 3, 'Macmillan',                 1912, 3, 3),
('Pride and Prejudice',                      'Jane Austen',                  '9780141439518', 3, 'Penguin Classics',          2002, 2, 2),
('Nineteen Eighty-Four',                     'George Orwell',                '9780451524935', 3, 'Signet Classics',           1961, 1, 1),
('A Brief History of Time',                  'Stephen Hawking',              '9780553380163', 4, 'Bantam',                    1998, 3, 3),
('The Selfish Gene',                         'Richard Dawkins',              '9780198788607', 4, 'Oxford University Press',   2016, 2, 2),
('Cosmos',                                   'Carl Sagan',                   '9780345539434', 4, 'Ballantine Books',          2013, 2, 2),
('Sapiens: A Brief History of Humankind',    'Yuval Noah Harari',            '9780062316097', 5, 'Harper',                    2015, 4, 4),
('Guns, Germs, and Steel',                   'Jared Diamond',                '9780393354324', 5, 'W. W. Norton',              2017, 2, 2),
('A History of Bangladesh',                  'Willem van Schendel',          '9781107076396', 5, 'Cambridge University Press',2020, 2, 2),
('Rich Dad Poor Dad',                        'Robert T. Kiyosaki',           '9781612680194', 6, 'Plata Publishing',          2017, 3, 3),
('Zero to One',                              'Peter Thiel',                  '9780804139298', 6, 'Crown Business',            2014, 2, 2),
('The Lean Startup',                         'Eric Ries',                    '9780307887894', 6, 'Crown Business',            2011, 2, 2);

-- ---------- Borrows (7) ----------
-- user ids: 2 = Rahim, 3 = Karim, 4 = Nusrat
INSERT INTO borrows (user_id, book_id, issue_date, due_date, return_date, fine, status) VALUES
-- currently issued, on time
(2, 1,  CURDATE() - INTERVAL 5 DAY,  CURDATE() + INTERVAL 9 DAY,  NULL, 0, 'ISSUED'),
(4, 4,  CURDATE() - INTERVAL 3 DAY,  CURDATE() + INTERVAL 11 DAY, NULL, 0, 'ISSUED'),
-- currently issued, OVERDUE (issued 20 days ago, due 6 days ago)
(2, 2,  CURDATE() - INTERVAL 20 DAY, CURDATE() - INTERVAL 6 DAY,  NULL, 0, 'ISSUED'),
(3, 3,  CURDATE() - INTERVAL 20 DAY, CURDATE() - INTERVAL 6 DAY,  NULL, 0, 'ISSUED'),
-- returned 6 days late -> fine 6 x 5 = 30 BDT
(3, 6,  CURDATE() - INTERVAL 30 DAY, CURDATE() - INTERVAL 16 DAY, CURDATE() - INTERVAL 10 DAY, 30.00, 'RETURNED'),
-- returned on time -> no fine
(4, 7,  CURDATE() - INTERVAL 25 DAY, CURDATE() - INTERVAL 11 DAY, CURDATE() - INTERVAL 12 DAY, 0, 'RETURNED'),
(2, 14, CURDATE() - INTERVAL 40 DAY, CURDATE() - INTERVAL 26 DAY, CURDATE() - INTERVAL 28 DAY, 0, 'RETURNED');
