# SQL conventions

Follow these in every `.sql` file (MySQL 8.0.16+).

## Naming

| Object | Pattern | Example |
|---|---|---|
| Table | singular, snake_case | `user_group` |
| Primary key column | `<table>_id`; subtypes use the FK | `copy_id`, `fk_person` |
| Foreign key column | `fk_<referenced table>` | `fk_library` |
| PK / FK constraint | `PK_<table>`, `FK_<table>_<referenced>` | `FK_copy_medium` |
| Unique / check constraint | `UQ_<table>_<name>`, `CHK_<table>_<name>` | `UQ_person_type`, `CHK_loan_dates` |
| View / trigger | `v_<name>`, `trg_<table>_<timing>_<event>` | `trg_loan_before_insert` |

## Formatting

Enforced by SQLFluff with the repo's `.sqlfluff` config. After every SQL change:

```bash
sqlfluff fix sql/    # format
sqlfluff lint sql/   # must report no violations
```

Do not align columns by hand, and do not use MySQL Workbench "Beautify" (different style).
Check the result: `fix` can qualify local trigger variables as columns, so the trigger turns rules RF01/RF03 off with `-- noqa`.

## Style

- Keywords, functions, types and literals uppercase; identifiers lowercase (constraint prefixes `PK_`/`FK_`/`UQ_`/`CHK_` stay uppercase).
- Explicit `INNER JOIN` / `LEFT JOIN … ON` with `AS` aliases; never comma joins.
- `NOT NULL`, `UNIQUE`, `CHECK` wherever the domain allows.
- Comments only for decisions that are not self-evident.
- Scope shortcuts get the "Limitation of the project scope" comment (see `relational-model.md`).

## Files

- Run in order: `01_schema.sql` → `02_seed_data.sql` → `03_queries.sql`. A new file takes the next number.
- Seed data: explicit IDs; loan dates relative to `CURRENT_DATE` so every loan status exists.
- Queries: a short comment above each saying what it analyses and why it is useful.
