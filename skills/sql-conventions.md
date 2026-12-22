# SQL conventions

Follow these in every `.sql` file. MySQL 8.0.16 or newer; tested on 8.0 and 26.7.

## Naming

| Object | Pattern | Example |
|---|---|---|
| Table | singular, snake_case | `user_group` |
| Primary key column | ER key name in snake_case; subtypes use the FK | `copy_id`, `group_id`, `fk_person` |
| Foreign key column | `fk_<referenced ER entity>` | `fk_medium`, `fk_library` (→ `library_branch`) |
| PK / FK constraint | `PK_<table>`, `FK_<table>_<referenced>` | `FK_copy_medium` |
| Unique / check constraint | Named only as table constraints: `UQ_<table>_<column>`, `CHK_<table>_<name>`. Inline column constraints keep MySQL's default names | `UQ_person_type`, `CHK_loan_dates` |
| View / trigger | `v_<name>`, `trg_<table>_<timing>_<event>` | `v_loan_status`, `trg_loan_before_insert` |
| Trigger variable | descriptive, no prefix, never equal to a column name | `open_loan_count` |

No reserved words as names (check the MySQL keyword list): `LIBRARY` is reserved since MySQL 9.4, so the table is `library_branch`.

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
- Explicit `INNER JOIN` / `LEFT JOIN … ON`; never comma joins.
- Qualify columns with the full table name (`loan.loan_date`). Aliases only for long names and always descriptive (`v_loan_status AS loan_status`); no one-letter aliases.
- `NOT NULL`, `UNIQUE`, `CHECK` wherever the domain allows.
- Comments only for decisions that are not self-evident.
- Scope shortcuts get the "Limitation of the project scope" comment (see `relational-model.md`).

## Files

- Run in order: `01_schema.sql` → `02_mock_data.sql` → `03_queries.sql`. A new file takes the next number.
- Mock data: explicit IDs; loan dates relative to `CURRENT_DATE` so every loan status exists.
- Queries: a short comment above each saying what it analyses and why it is useful.
