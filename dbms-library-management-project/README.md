# Library Management System – DBMS Mini Project

A MySQL 8.0 relational database project demonstrating core Database Management System concepts.

## Overview

The Library Management System stores library members, authors, books, borrowing records, and fines. It supports common library operations and demonstrates how a relational database maintains consistency using keys, constraints, relationships, transactions, views, stored procedures, triggers, and indexes.

## Technologies

- MySQL 8.0+
- SQL
- MySQL Workbench (recommended)

## Folder structure

```text
dbms-library-management-project/
├── README.md
├── sql/
│   ├── 01_library_management_setup.sql
│   └── 02_library_management_queries.sql
└── docs/
    ├── project-report.md
    └── er-diagram.md
```

## Tables and relationships

| Table | Purpose |
|---|---|
| `members` | Library member details |
| `authors` | Author details |
| `books` | Book catalogue and copy availability |
| `book_authors` | Resolves the many-to-many book/author relationship |
| `loans` | Book borrowing and return records |
| `fines` | Fine details associated with a loan |

Relationships:
- One member can have many loans.
- One book can appear in many loans.
- Books and authors have a many-to-many relationship through `book_authors`.
- A loan can have zero or one fine.

## DBMS concepts demonstrated

- Relational schema design and normalization
- Primary keys and foreign keys
- Unique, NOT NULL, CHECK and ENUM constraints
- One-to-many and many-to-many relationships
- JOIN, GROUP BY, HAVING and subqueries
- Common Table Expressions (CTEs) and window functions
- Views and stored procedures
- Triggers for copy availability and return processing
- Transactions (`START TRANSACTION`, `COMMIT`)
- Indexes and `EXPLAIN ANALYZE`

## How to run

1. Install MySQL Server 8.0+ and open MySQL Workbench.
2. Connect to your local MySQL server.
3. Open `sql/01_library_management_setup.sql` and execute the entire script.
4. Open `sql/02_library_management_queries.sql` and run the queries individually.
5. Check the result grids and stored procedure output.
6. To test the return trigger, uncomment the final UPDATE example in the query file and run it once.

**Important:** The setup script drops and recreates this project's tables. Use it only in a practice environment; do not run it in a database containing data you need.

## Sample data

The setup script inserts 12 members, 12 authors, 12 books, 12 book-author mappings, 10 loans, and 4 fine records. The data is fictional.

## Before submitting

- Run the scripts yourself and confirm they work.
- Add your name and GitHub username to the report.
- Capture screenshots of table structures and query outputs.
- Include screenshots of the trigger test and `EXPLAIN ANALYZE` output if required.
- Do not claim that you tested anything until you have run it.

## Author

Add your name here.
