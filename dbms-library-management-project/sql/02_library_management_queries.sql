-- DBMS Library Management System: demonstration queries
USE library_management;

-- 1. Display all books with their authors.
SELECT b.book_id, b.title, b.category,
       GROUP_CONCAT(a.author_name ORDER BY a.author_name SEPARATOR ', ') AS authors,
       b.available_copies, b.total_copies
FROM books b
LEFT JOIN book_authors ba ON ba.book_id = b.book_id
LEFT JOIN authors a ON a.author_id = ba.author_id
GROUP BY b.book_id, b.title, b.category, b.available_copies, b.total_copies
ORDER BY b.title;

-- 2. List active loans with member and book details (view).
SELECT * FROM active_loans_view ORDER BY due_date;

-- 3. Count books borrowed by each member.
SELECT m.member_id, m.full_name, COUNT(l.loan_id) AS total_loans
FROM members m
LEFT JOIN loans l ON l.member_id = m.member_id
GROUP BY m.member_id, m.full_name
ORDER BY total_loans DESC, m.full_name;

-- 4. Find books that have never been borrowed.
SELECT b.book_id, b.title
FROM books b
LEFT JOIN loans l ON l.book_id = b.book_id
WHERE l.loan_id IS NULL;

-- 5. Find members with more than one loan.
SELECT m.member_id, m.full_name, COUNT(*) AS loan_count
FROM members m
JOIN loans l ON l.member_id = m.member_id
GROUP BY m.member_id, m.full_name
HAVING COUNT(*) > 1;

-- 6. Rank books by number of loans using a window function.
WITH book_loan_counts AS (
    SELECT b.book_id, b.title, COUNT(l.loan_id) AS loan_count
    FROM books b
    LEFT JOIN loans l ON l.book_id = b.book_id
    GROUP BY b.book_id, b.title
)
SELECT book_id, title, loan_count,
       DENSE_RANK() OVER (ORDER BY loan_count DESC) AS popularity_rank
FROM book_loan_counts
ORDER BY popularity_rank, title;

-- 7. Use a subquery to find books with above-average borrowing count.
SELECT b.book_id, b.title, COUNT(l.loan_id) AS loan_count
FROM books b
LEFT JOIN loans l ON l.book_id = b.book_id
GROUP BY b.book_id, b.title
HAVING COUNT(l.loan_id) > (
    SELECT AVG(book_count)
    FROM (
        SELECT COUNT(*) AS book_count
        FROM loans
        GROUP BY book_id
    ) AS per_book
);

-- 8. Call the stored procedure for member 1.
CALL GetMemberLoanHistory(1);

-- 9. Transaction example: add a new member safely.
START TRANSACTION;
INSERT INTO members (full_name, email, phone, joined_on, member_status)
VALUES ('Demo Member','demo.member@example.com','9000000099',CURDATE(),'Active');
COMMIT;

-- 10. Inspect an indexed search plan.
EXPLAIN ANALYZE
SELECT loan_id, member_id, book_id, loan_date
FROM loans FORCE INDEX (idx_loans_member_date)
WHERE member_id = 1 AND loan_date >= '2025-01-01';

-- 11. Example update to return an active loan (use an existing borrowed loan).
-- Uncomment and execute separately if you want to test the return trigger:
-- UPDATE loans SET loan_status='Returned', return_date=CURDATE()
-- WHERE loan_id=1 AND loan_status='Borrowed';
