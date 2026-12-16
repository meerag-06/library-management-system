# ER Diagram – Library Management System

```mermaid
erDiagram
    MEMBERS ||--o{ LOANS : borrows
    BOOKS ||--o{ LOANS : appears_in
    BOOKS ||--o{ BOOK_AUTHORS : has
    AUTHORS ||--o{ BOOK_AUTHORS : writes
    LOANS ||--o| FINES : may_have

    MEMBERS {
        int member_id PK
        varchar full_name
        varchar email UK
        varchar phone
        date joined_on
        enum member_status
    }
    AUTHORS {
        int author_id PK
        varchar author_name
        varchar country
    }
    BOOKS {
        int book_id PK
        varchar isbn UK
        varchar title
        varchar category
        int total_copies
        int available_copies
    }
    BOOK_AUTHORS {
        int book_id PK, FK
        int author_id PK, FK
    }
    LOANS {
        int loan_id PK
        int member_id FK
        int book_id FK
        date loan_date
        date due_date
        date return_date
        enum loan_status
    }
    FINES {
        int fine_id PK
        int loan_id FK, UK
        decimal amount
        enum paid_status
    }
```

`book_authors` is a junction table that resolves the many-to-many relationship between books and authors.
