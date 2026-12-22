# Relational model

How `er-model.md` is implemented in `sql/01_schema.sql`.
Naming and style: `sql-conventions.md`.

## Specializations (Person, Medium)

- One table per subtype; its PK is also the FK to the supertype.
- Disjointness: the supertype has a discriminator (`person.person_type`, `medium.medium_type`) with `UNIQUE (id, type)`. Each subtype repeats the discriminator, fixed by a `CHECK`, and references the supertype with a composite FK on (id, type).
- Subtype FKs have no `ON DELETE CASCADE` (MySQL forbids referential actions on columns used in a `CHECK`). Delete the subtype row first.
- Not enforced: total participation (every person/medium has a subtype row).

## Relationships

| ER | Table | Key |
|---|---|---|
| loan_of | `loan` | Surrogate `loan_id` (same customer can borrow a copy again) |
| participates_in | `participation` | (contributor, medium, role) |
| publishes | `publishes` | (publisher, medium) |
| has_subject | `medium_subject` | (medium, subject_area) |
| has_address (1:1) | `library_branch.fk_address` (table for entity Library; `LIBRARY` is reserved since MySQL 9.4) | `UNIQUE` |
| 1:N relationships | FK column on the N side | |

`ON DELETE CASCADE` only on the three junction tables, never on `loan` (loans are history).

## Loans, reservations, reminders

- **Due date** is derived, not stored. View `v_loan_status` calculates `due_date` and `status` (Returned, Reserved, Active, Overdue).
- **Reservation** = loan with a future `loan_date` (group decision, no extra table).
- **Reminders** = rows of `v_loan_status` with status `Overdue` (query Q3).
- **Trigger** `trg_loan_before_insert` rejects a new loan when:
  1. the customer already has `max_loans` open loans/reservations,
  2. the customer is younger than `medium.required_age` (or has no birth date),
  3. the copy has an open loan/reservation overlapping the new period, or an overdue (not returned) loan.
  Rules 1 and 3 skip rows inserted with a `return_date` (history).
  The trigger runs on `INSERT` only; edits of existing loans are not checked (documented limitation).

## Scope decisions

Deliberate simplifications. Do not "fix" them; apply the same reasoning to similar cases.

- **`ENUM` instead of lookup tables**, marked in the DDL with `-- Limitation of the project scope. In reality we would create another table.` Used for: `medium.epoch`, `medium.language`, `contributor.country_of_origin`, `copy.format`, `movie.resolution`. Value lists are intentionally incomplete.
- **Switzerland only:** `address.postcode` is `SMALLINT` 1000–9999; `customer.phone_number` is `+41` + 9 digits.
