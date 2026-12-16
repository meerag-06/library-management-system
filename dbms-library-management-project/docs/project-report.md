# Library Management System
## DBMS Mini Project Report

**Student name:** [Your Name]  
**Subject:** Database Management Systems (DBMS)  
**Database platform:** MySQL 8.0+  
**Project type:** Relational database application

## 1. Abstract

The Library Management System is a relational database project designed to organize library information and borrowing activities. It maintains details about members, books, authors, loans, and fines. The database uses keys and constraints to maintain data integrity and includes SQL queries, views, stored procedures, triggers, indexes, and transaction examples.

## 2. Problem statement

Maintaining library records manually can lead to duplicate entries, incorrect availability information, and difficulty tracking borrowed books. A database system can organize these records, connect related information, and make searching and reporting easier.

## 3. Objectives

- Store member, book, author, loan, and fine information.
- Maintain relationships between entities.
- Prevent invalid data through constraints.
- Track book availability when books are borrowed and returned.
- Generate reports using SQL queries.
- Demonstrate important DBMS features such as transactions, views, procedures, triggers, and indexes.

## 4. Modules

1. **Member Management:** stores member details and membership status.
2. **Book Management:** stores ISBN, title, category, publisher, and copy counts.
3. **Author Management:** stores author information and maps authors to books.
4. **Loan Management:** records issue date, due date, return date, and loan status.
5. **Fine Management:** records fine amount and payment status.
6. **Reports:** provides book lists, active loans, borrowing counts, and popularity rankings.

## 5. Database design

The database contains six tables: `members`, `authors`, `books`, `book_authors`, `loans`, and `fines`.

### Relationships

- A member can have multiple loan records.
- A book can have multiple loan records over time.
- A book can have multiple authors, and an author can write multiple books. The `book_authors` junction table implements this many-to-many relationship.
- Each fine is linked to one loan.

### Keys and constraints

Primary keys uniquely identify records. Foreign keys maintain referential integrity. Unique constraints prevent duplicate member emails and ISBN values. Check constraints validate copy counts, loan dates, and fine amounts.

## 6. Normalization

The design separates members, books, authors, loans, and fines into related tables to reduce repeated data. The many-to-many relationship between books and authors is resolved using `book_authors`. Each table has a primary key, and non-key attributes describe the entity represented by that table. This structure is intended to follow the principles of 1NF, 2NF, and 3NF for the modeled data.

## 7. DBMS concepts implemented

- DDL: `CREATE DATABASE`, `CREATE TABLE`, `CREATE VIEW`, `CREATE INDEX`.
- DML: `INSERT`, `UPDATE`.
- DQL: `SELECT`, joins, grouping, subqueries and window functions.
- Integrity constraints: primary key, foreign key, unique, check and not-null.
- View: `active_loans_view`.
- Stored procedure: `GetMemberLoanHistory`.
- Triggers: check book availability before a loan, reduce available copies after borrowing, and restore a copy when a loan is returned.
- Transaction: a sample member insert using `START TRANSACTION` and `COMMIT`.
- Indexing: indexes on book title/category and common loan lookup columns.

## 8. Sample data

The project includes fictional sample data: 12 members, 12 authors, 12 books, 12 book-author mappings, 10 loans, and 4 fine records.

## 9. Testing and expected checks

After running the setup script:
- `SELECT * FROM members;` should show the sample members.
- `SELECT * FROM books;` should show the catalogue and current available-copy counts.
- `SELECT * FROM active_loans_view;` should show loans that are still borrowed.
- `CALL GetMemberLoanHistory(1);` should show the borrowing history for member 1.
- Returning a borrowed loan using the example update should increase the corresponding book's available-copy count by one.

Capture your own MySQL Workbench screenshots after executing these checks. Do not insert fabricated output or performance measurements.

## 10. Conclusion

The Library Management System demonstrates how a relational database can organize library records and support borrowing-related operations. It applies DBMS fundamentals including relational design, normalization, integrity constraints, SQL queries, transactions, views, stored procedures, triggers, and indexes.

## 11. Future enhancements

- Build a web interface for librarians and members.
- Add role-based access control.
- Add automated overdue-fine calculation.
- Add reservation and renewal features.
- Add audit logs and reporting dashboards.

## 12. Evidence to attach

Add screenshots of:
1. Database tables in MySQL Workbench.
2. Table structures and foreign-key relationships.
3. Book catalogue with author names.
4. Active loans view.
5. Member loan-history stored procedure output.
6. Successful return-trigger test.
7. Query execution plan.

**Declaration:** This is a practice DBMS project. Add execution evidence only after personally running the scripts.
