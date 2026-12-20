# Library System — Project Documentation

Database Technologies, HS26 — Alex Lengyel, Justin Vogler, Pascal Walther, Dennis Berg

## 1. Requirements

A group of Swiss public libraries needs a system to manage media, customers and loans.

**Libraries and media**

1. There are several **libraries**, each with a name and exactly one address.
2. **Media** are books, audiobooks or movies (disjoint). Every medium has a title, language, epoch, publication date and minimum age. Books have an ISBN and page count, audiobooks an ISBN and runtime, movies an ISAN, runtime and resolution.
3. A medium has one or more **subject areas** and one or more **publishers**.
4. **Contributors** (authors, narrators, directors, translators, …) take part in media, each time in a **role**. Their country of origin can be recorded.
5. A library owns **copies** of media. Each copy has a format and its own loan period, so lending times differ between media.

**Customers and loans**

6. **Customers** have a name, date of birth, email, Swiss phone number and address. Several customers can share an address.
7. Each customer belongs to one **user group** (e.g. Adult, Student, Child), which sets the maximum number of open loans.
8. Customers **borrow** copies. Loan date and return date are recorded; the due date is the loan date plus the copy's loan period.
9. Customers can **reserve** a copy for a future date.
10. A copy cannot be loaned twice for the same period, a customer cannot exceed the user group limit, and a customer must be old enough for the medium.
11. **Reminders** for overdue loans, with the customer's contact data, can be created at any time.

Customers and contributors are both **persons** (first, middle and last name, date of birth). Only Swiss addresses and phone numbers are supported.

## 2. ER model

![Library ER diagram](library_er_diagram.png)

14 entity types (incl. subtypes), 4 N:M relationships.

| Decision | Reason |
|---|---|
| Disjoint specializations Person → Customer / Contributor and Medium → Book / Audiobook / Movie | Shared attributes once in the supertype, specific ones in the subtype |
| Ternary `participates_in` (Contributor, Medium, Role) | A contributor always takes part in a medium in a specific role |
| Loan period on `Copy`, not `Medium` | Copies of the same medium can have different loan periods |
| `Loan_id` as key of `loan_of` | A customer can borrow the same copy several times |
| `Due_date` derived | Calculated from loan date and loan period, so it cannot become inconsistent |
| No reservation or reminder entity | A reservation is a future loan; reminders are a query on overdue loans. Keeps the model small |

## 3. Relational model

DDL: [`sql/01_schema.sql`](../sql/01_schema.sql)

| Topic | Implementation |
|---|---|
| Specializations | One table per subtype; its PK is also the FK to the supertype. Disjointness via a discriminator column (`person_type`, `medium_type`) and a composite FK on (id, type) |
| N:M relationships | Junction tables `loan`, `participation`, `publishes`, `medium_subject` |
| Table names | `library_branch` for the entity Library: `LIBRARY` is a reserved word since MySQL 9.4 |
| 1:1 `has_address` | `library_branch.fk_address` is `UNIQUE` |
| Extra constraints | `CHECK`: Swiss postcode and phone number, email format, ISBN-13, age 0–18, positive loan days, pages and runtime, return date ≥ loan date. `UNIQUE`: email, ISBN, ISAN, names of user groups, roles and subject areas |
| Deletes | `ON DELETE CASCADE` only on `participation`, `publishes`, `medium_subject`. Loans are history and are not cascaded |
| View `v_loan_status` | Calculates the due date and status (Returned, Reserved, Active, Overdue) |
| Trigger `trg_loan_before_insert` | Enforces requirement 10: user group limit, minimum age, no overlapping loans of a copy (an overdue copy is never free) |
| Scope limitation | Language, epoch, country, copy format and resolution are `ENUM`s instead of lookup tables (marked in the DDL) |

**Known limitations** (deliberate, for the project scope):

- The trigger checks the rules only when a loan is created. Editing an existing loan (other date, copy or customer) is not checked.
- A reservation is a loan of one specific copy from a fixed date. There is no queue and no "next free copy of a medium". A reservation that is not picked up becomes `Active` and later `Overdue` on its own.
- Loans entered with a return date (history) skip the loan limit and overlap checks.
- Total specialization is not enforced: a person or medium can exist without a subtype row.
- A copy's format is not checked against the medium type (a book could get a DVD copy).
- New `ENUM` values need a schema change; only Swiss addresses and phone numbers are supported.

## 4. Queries and test data

- **Test (mock) data:** [`sql/02_mock_data.sql`](../sql/02_mock_data.sql) — 3 libraries, 6 customers, 9 contributors, 8 media, 14 copies, 21 loans. Loan dates are relative to the current date, so returned, active, overdue and reserved loans always exist.
- **Queries:** [`sql/03_queries.sql`](../sql/03_queries.sql)

| # | Analysis | Techniques |
|---|---|---|
| Q1 | Loans per library and subject area | 5-table join, `COUNT`, `GROUP BY` |
| Q2 | Popular media and loans per copy | `LEFT JOIN`, `GROUP BY`, `HAVING` |
| Q3 | Reminder list of overdue loans | View, 6-table join |
| Q4 | Loan duration and late returns per user group and medium type | `AVG`, `SUM(CASE WHEN …)`, `GROUP BY` |
| Q5 | Most borrowed contributors per role | Ternary relationship, `GROUP BY`, `HAVING` |
| Q6 | Remaining loan quota per customer | View, `SUM(CASE WHEN …)`, `GROUP BY` |

Example result of Q2 (media loaned at least 3 times; many loans per copy suggests buying another copy):

| title | medium_type | loans | copies | loans_per_copy |
|---|---|---|---|---|
| Dune | Book | 4 | 2 | 2.0 |
| The Three-Body Problem | Book | 4 | 2 | 2.0 |
| Dune: Part One | Movie | 3 | 2 | 1.5 |
| Parasite | Movie | 3 | 2 | 1.5 |

**Trigger test:** these inserts are rejected as expected: a 14-year-old borrowing *Parasite* (age 16), loaning a copy that is already loaned or overdue, and a child exceeding 3 loans.

## 5. Reflection

> **Draft — adapt with the group's own experience before submitting.**

- **Scope:** `ENUM`s, Switzerland only, and no extra entities for reservations and reminders kept the model understandable. The cost: every new `ENUM` value needs a schema change, and a reservation looks like a loan entered in advance.
- **Specializations** were harder than expected. A plain FK does not stop a person from being both customer and contributor; a discriminator with a composite FK does. Total participation is still not enforced.
- **Trigger:** some rules depend on other rows or tables (open loans, age, loan days) and cannot be a `CHECK`. Calculating the due date in a view avoids storing inconsistent data.
- **Next steps** with more time: lookup tables instead of `ENUM`s, overdue fees, a separate reservation entity with a queue.
