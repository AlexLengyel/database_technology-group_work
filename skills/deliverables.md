# Deliverables

Source: `project_requirements/semester_project_description.pdf`.

## Required

| # | Deliverable | Where |
|---|---|---|
| 1 | Requirements description (numbered, like the lecture examples) | `docs/documentation.md` §1 |
| 2 | ER model (≥ 8 entity types, ≥ 1 N:M) + design decisions | `docs/library_er_diagram.png`, §2 |
| 3 | Relational model as MySQL DDL with correct foreign keys | `sql/01_schema.sql`, §3 |
| 4 | ≥ 1 query: ≥ 2 tables, aggregate function, `GROUP BY` + test data | `sql/03_queries.sql`, `sql/02_seed_data.sql`, §4 |
| 5 | Short reflection | §5 |

## For the top grade

Exceed the minimum, e.g.:
- several complex relationships,
- additional constraints (`CHECK`, `UNIQUE`, `NOT NULL`),
- several queries or a more complex one (e.g. `HAVING`),
- triggers.

Current state: all covered (4 N:M, 19 `CHECK`s, 6 queries with 2 `HAVING`, 1 trigger + 1 view). Open: the group finalizes the reflection.
