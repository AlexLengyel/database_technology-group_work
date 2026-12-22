# Agent guide — Library System (Database Technologies, HS26)

Semester group project: a MySQL database for a library administration system.
Counts 30% of the module grade.

## Core rules

1. **The ER model is final.** `docs/library_er_diagram.png` is ground truth. Do not redesign it; flag problems to the group instead.
2. **School-project scope.** No extra tables where an `ENUM`/`VARCHAR` will do; Switzerland only. Details: `skills/relational-model.md` → Scope decisions.
3. **Clean code.** Follow `skills/sql-conventions.md`; run `sqlfluff fix sql/` and `sqlfluff lint sql/` after every SQL change.
4. **MySQL only:** 8.0.16 or newer; tested on 8.0 and 26.7. No reserved words as names (e.g. `LIBRARY` since MySQL 9.4).

## What to read

| Task | Read |
|---|---|
| Understand the data model | `skills/er-model.md` |
| Change the schema, view or trigger | `skills/relational-model.md`, `skills/sql-conventions.md` |
| Write queries or test data | `skills/sql-conventions.md` (+ `skills/relational-model.md` for loan rules) |
| Check what the submission needs | `skills/deliverables.md` |
| Edit the submission text | `docs/documentation.md` |

Original brief (only if the files above are not enough): `project_requirements/`.

## Repo layout

| Path | Content |
|---|---|
| `sql/01_schema.sql` | Tables, constraints, view, trigger (drops and recreates the DB) |
| `sql/02_mock_data.sql` | Test data |
| `sql/03_queries.sql` | Analytical queries |
| `docs/` | Submission text + ER diagram |
| `skills/` | Reference docs for agents |
| `.sqlfluff` | SQL formatting rules |
| `project_requirements/` | Project brief as PDF and text (do not edit) |
