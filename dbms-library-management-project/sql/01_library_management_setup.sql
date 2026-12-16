-- DBMS Mini Project: Library Management System
-- MySQL 8.0+
-- Run this script first. It creates and populates the database.

CREATE DATABASE IF NOT EXISTS library_management;
USE library_management;

SET FOREIGN_KEY_CHECKS = 0;
DROP VIEW IF EXISTS active_loans_view;
DROP TRIGGER IF EXISTS trg_loans_before_insert;
DROP TRIGGER IF EXISTS trg_loans_after_insert;
DROP TRIGGER IF EXISTS trg_loans_after_update;
DROP PROCEDURE IF EXISTS GetMemberLoanHistory;
DROP TABLE IF EXISTS fines;
DROP TABLE IF EXISTS loans;
DROP TABLE IF EXISTS book_authors;
DROP TABLE IF EXISTS books;
DROP TABLE IF EXISTS authors;
DROP TABLE IF EXISTS members;
SET FOREIGN_KEY_CHECKS = 1;

CREATE TABLE members (
    member_id INT AUTO_INCREMENT PRIMARY KEY,
    full_name VARCHAR(100) NOT NULL,
    email VARCHAR(120) NOT NULL UNIQUE,
    phone VARCHAR(20),
    joined_on DATE NOT NULL,
    member_status ENUM('Active', 'Inactive') NOT NULL DEFAULT 'Active'
) ENGINE=InnoDB;

CREATE TABLE authors (
    author_id INT AUTO_INCREMENT PRIMARY KEY,
    author_name VARCHAR(100) NOT NULL,
    country VARCHAR(60)
) ENGINE=InnoDB;

CREATE TABLE books (
    book_id INT AUTO_INCREMENT PRIMARY KEY,
    isbn VARCHAR(20) NOT NULL UNIQUE,
    title VARCHAR(180) NOT NULL,
    category VARCHAR(60) NOT NULL,
    publisher VARCHAR(100),
    publication_year YEAR,
    total_copies INT NOT NULL DEFAULT 1,
    available_copies INT NOT NULL DEFAULT 1,
    CONSTRAINT chk_total_copies CHECK (total_copies >= 0),
    CONSTRAINT chk_available_copies CHECK (
        available_copies >= 0 AND available_copies <= total_copies
    )
) ENGINE=InnoDB;

-- A book can have multiple authors; an author can write multiple books.
CREATE TABLE book_authors (
    book_id INT NOT NULL,
    author_id INT NOT NULL,
    PRIMARY KEY (book_id, author_id),
    CONSTRAINT fk_book_authors_book FOREIGN KEY (book_id)
        REFERENCES books(book_id) ON DELETE CASCADE,
    CONSTRAINT fk_book_authors_author FOREIGN KEY (author_id)
        REFERENCES authors(author_id) ON DELETE CASCADE
) ENGINE=InnoDB;

CREATE TABLE loans (
    loan_id INT AUTO_INCREMENT PRIMARY KEY,
    member_id INT NOT NULL,
    book_id INT NOT NULL,
    loan_date DATE NOT NULL,
    due_date DATE NOT NULL,
    return_date DATE NULL,
    loan_status ENUM('Borrowed', 'Returned') NOT NULL DEFAULT 'Borrowed',
    CONSTRAINT fk_loans_member FOREIGN KEY (member_id)
        REFERENCES members(member_id),
    CONSTRAINT fk_loans_book FOREIGN KEY (book_id)
        REFERENCES books(book_id),
    CONSTRAINT chk_loan_dates CHECK (due_date >= loan_date),
    CONSTRAINT chk_return_date CHECK (
        return_date IS NULL OR return_date >= loan_date
    )
) ENGINE=InnoDB;

CREATE TABLE fines (
    fine_id INT AUTO_INCREMENT PRIMARY KEY,
    loan_id INT NOT NULL UNIQUE,
    amount DECIMAL(8,2) NOT NULL,
    paid_status ENUM('Unpaid', 'Paid') NOT NULL DEFAULT 'Unpaid',
    CONSTRAINT fk_fines_loan FOREIGN KEY (loan_id)
        REFERENCES loans(loan_id) ON DELETE CASCADE,
    CONSTRAINT chk_fine_amount CHECK (amount >= 0)
) ENGINE=InnoDB;

-- Trigger: prevent borrowing when no copy is available.
DELIMITER //
CREATE TRIGGER trg_loans_before_insert
BEFORE INSERT ON loans
FOR EACH ROW
BEGIN
    DECLARE copies_available INT;
    SELECT available_copies INTO copies_available
    FROM books
    WHERE book_id = NEW.book_id
    FOR UPDATE;

    IF copies_available IS NULL OR copies_available <= 0 THEN
        SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'No available copy of this book';
    END IF;
END//

-- Trigger: reduce available copies when a book is borrowed.
CREATE TRIGGER trg_loans_after_insert
AFTER INSERT ON loans
FOR EACH ROW
BEGIN
    UPDATE books
    SET available_copies = available_copies - 1
    WHERE book_id = NEW.book_id;
END//

-- Trigger: restore a copy when a borrowed book is marked returned.
CREATE TRIGGER trg_loans_after_update
AFTER UPDATE ON loans
FOR EACH ROW
BEGIN
    IF OLD.loan_status = 'Borrowed'
       AND NEW.loan_status = 'Returned' THEN
        UPDATE books
        SET available_copies = available_copies + 1
        WHERE book_id = NEW.book_id;
    END IF;
END//
DELIMITER ;

-- View: current borrowed books with member and book details.
CREATE VIEW active_loans_view AS
SELECT
    l.loan_id,
    m.member_id,
    m.full_name,
    b.book_id,
    b.title,
    l.loan_date,
    l.due_date,
    DATEDIFF(CURDATE(), l.due_date) AS days_past_due
FROM loans AS l
JOIN members AS m ON m.member_id = l.member_id
JOIN books AS b ON b.book_id = l.book_id
WHERE l.loan_status = 'Borrowed';

-- Stored procedure: retrieve a member's borrowing history.
DELIMITER //
CREATE PROCEDURE GetMemberLoanHistory(IN p_member_id INT)
BEGIN
    SELECT
        l.loan_id,
        b.title,
        l.loan_date,
        l.due_date,
        l.return_date,
        l.loan_status
    FROM loans AS l
    JOIN books AS b ON b.book_id = l.book_id
    WHERE l.member_id = p_member_id
    ORDER BY l.loan_date DESC, l.loan_id DESC;
END//
DELIMITER ;

-- Indexes for common searches and joins.
CREATE INDEX idx_books_title ON books(title);
CREATE INDEX idx_books_category ON books(category);
CREATE INDEX idx_loans_member_date ON loans(member_id, loan_date);
CREATE INDEX idx_loans_book_status ON loans(book_id, loan_status);
CREATE INDEX idx_loans_due_status ON loans(loan_status, due_date);

-- Sample members (12)
INSERT INTO members (full_name, email, phone, joined_on, member_status) VALUES
('Aarav Sharma','aarav.sharma@example.com','9000000001','2025-01-05','Active'),
('Diya Patel','diya.patel@example.com','9000000002','2025-01-08','Active'),
('Rohan Iyer','rohan.iyer@example.com','9000000003','2025-01-12','Active'),
('Ananya Reddy','ananya.reddy@example.com','9000000004','2025-01-18','Active'),
('Vikram Nair','vikram.nair@example.com','9000000005','2025-02-02','Active'),
('Meera Krishnan','meera.krishnan@example.com','9000000006','2025-02-10','Active'),
('Kabir Singh','kabir.singh@example.com','9000000007','2025-02-14','Inactive'),
('Ishita Das','ishita.das@example.com','9000000008','2025-02-20','Active'),
('Arjun Menon','arjun.menon@example.com','9000000009','2025-03-01','Active'),
('Sara Khan','sara.khan@example.com','9000000010','2025-03-07','Active'),
('Neil Thomas','neil.thomas@example.com','9000000011','2025-03-15','Active'),
('Kavya Rao','kavya.rao@example.com','9000000012','2025-03-21','Active');

-- Sample authors (12)
INSERT INTO authors (author_name, country) VALUES
('R. K. Narayan','India'),
('J. K. Rowling','United Kingdom'),
('George Orwell','United Kingdom'),
('Paulo Coelho','Brazil'),
('A. P. J. Abdul Kalam','India'),
('Chetan Bhagat','India'),
('Jane Austen','United Kingdom'),
('Yuval Noah Harari','Israel'),
('Agatha Christie','United Kingdom'),
('Stephen Hawking','United Kingdom'),
('Khaled Hosseini','Afghanistan'),
('Sudha Murty','India');

-- Sample books (12)
INSERT INTO books
(isbn, title, category, publisher, publication_year, total_copies, available_copies)
VALUES
('9788185986173','Malgudi Days','Fiction','Indian Thought Publications',1943,4,4),
('9780747532699','Harry Potter and the Philosopher''s Stone','Fantasy','Bloomsbury',1997,5,5),
('9780451524935','1984','Dystopian','Signet Classics',1949,3,3),
('9780062315007','The Alchemist','Fiction','HarperOne',1988,4,4),
('9788173711466','Wings of Fire','Biography','Universities Press',1999,5,5),
('9788129142146','Five Point Someone','Fiction','Rupa',2004,3,3),
('9780141439518','Pride and Prejudice','Romance','Penguin Classics',1813,2,2),
('9780062316097','Sapiens','Non-fiction','Harper',2011,3,3),
('9780007119318','Murder on the Orient Express','Mystery','HarperCollins',1934,3,3),
('9780553380163','A Brief History of Time','Science','Bantam',1988,2,2),
('9781594631931','The Kite Runner','Fiction','Riverhead Books',2003,3,3),
('9780143333167','Wise and Otherwise','Short Stories','Penguin India',2002,4,4);

-- Author/book mapping
INSERT INTO book_authors (book_id, author_id) VALUES
(1,1),(2,2),(3,3),(4,4),(5,5),(6,6),
(7,7),(8,8),(9,9),(10,10),(11,11),(12,12);

-- Sample loans (10). Triggers automatically update available_copies.
INSERT INTO loans (member_id, book_id, loan_date, due_date, return_date, loan_status) VALUES
(1,1,'2025-06-01','2025-06-15',NULL,'Borrowed'),
(2,2,'2025-06-02','2025-06-16',NULL,'Borrowed'),
(3,3,'2025-06-03','2025-06-17','2025-06-12','Returned'),
(4,4,'2025-06-04','2025-06-18',NULL,'Borrowed'),
(5,5,'2025-06-05','2025-06-19','2025-06-18','Returned'),
(6,6,'2025-06-06','2025-06-20',NULL,'Borrowed'),
(7,7,'2025-06-07','2025-06-21','2025-06-19','Returned'),
(8,8,'2025-06-08','2025-06-22',NULL,'Borrowed'),
(9,9,'2025-06-09','2025-06-23','2025-06-22','Returned'),
(10,10,'2025-06-10','2025-06-24',NULL,'Borrowed');

-- Add sample fines for returned/overdue loan examples.
INSERT INTO fines (loan_id, amount, paid_status) VALUES
(3,0.00,'Paid'),
(5,20.00,'Unpaid'),
(7,10.00,'Paid'),
(9,0.00,'Paid');

-- Update loan statuses for returned books; trigger restores stock.
UPDATE loans
SET loan_status = 'Returned'
WHERE loan_id IN (3,5,7,9);

ANALYZE TABLE members, authors, books, book_authors, loans, fines;
