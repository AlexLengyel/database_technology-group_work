# Library System — Database Technologies Semester Project

MySQL database for a library administration system: media (books, audiobooks, movies), copies, customers, loans and reservations, contributors, publishers, subject areas and locations.
Group work for Database Technologies (HS26), 30% of the module grade.

**Submission text:** [`docs/documentation.md`](docs/documentation.md) (requirements, ER model, relational model, queries, reflection).

## Run

Requires MySQL 8.0.16 or newer (tested on 8.0 and 26.7). In MySQL Workbench, open and run the three files in this order.

```bash
mysql -u root -p < sql/01_schema.sql     # drops and recreates the database
mysql -u root -p < sql/02_mock_data.sql
mysql -u root -p < sql/03_queries.sql
```

## Formatting

SQL is formatted with [SQLFluff](https://sqlfluff.com) (config: `.sqlfluff`). Before committing SQL changes:

```bash
pip install sqlfluff   # once
sqlfluff fix sql/
sqlfluff lint sql/     # must report no violations
```

## Structure

```
.
├── sql/
│   ├── 01_schema.sql       # tables, constraints, view, trigger
│   ├── 02_mock_data.sql    # test data
│   └── 03_queries.sql      # analytical queries
├── docs/
│   ├── documentation.md    # submission text
│   └── library_er_diagram.png
├── project_requirements/   # brief and grading criteria
├── skills/                 # reference docs for coding agents
├── .sqlfluff               # SQL formatting rules
└── AGENTS.md               # entry point for coding agents
```

## Status

- [x] Requirements description
- [x] ER model + design decisions
- [x] Relational model (DDL, constraints, view, trigger)
- [x] Queries + test data
- [ ] Reflection (draft, group to finalize)

## Team

- [Alex Lengyel](https://github.com/AlexLengyel)
- [Justin Vogler](https://github.com/JustinVfhnw)
- [Pascal Walther](https://github.com/PascalW24)
- [Dennis Berg](https://github.com/DBRGGTHB)
