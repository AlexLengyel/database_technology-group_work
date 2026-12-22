# Library System — Project Documentation

Database Technologies, HS26 — Alex Lengyel, Justin Vogler, Pascal Walther, Dennis Berg

## 1. Requirements

A group of Swiss public libraries needs a system to manage media, customers and loans.

**Libraries and media**

1. There are several **libraries**, each with a name and exactly one address.
2. **Media** are books, audiobooks or movies (disjoint). Every medium has a title, language, epoch, publication date and minimum age. Books have an ISBN and page count, audiobooks an ISBN and runtime, movies an ISAN, runtime and resolution.
3. A medium has one or more **subject areas** and one or more **publishers**.
4. **Contributors** (authors, narrators, directors, translators, …) take part in media, each time in a **role**. Their country of origin can be recorded.
5. A library owns **copies** of media. Each copy has a format and its own loan period, allowing different copies of the same medium to have different loan periods.

**Customers and loans**

6. **Customers** have a name, date of birth, email, Swiss phone number and address. Several customers can share an address.
7. Each customer belongs to one **user group** (e.g. Adult, Student, Child), which sets the maximum number of open loans.
8. Customers **borrow** copies. The loan date is recorded when a loan is created. The actual return date is recorded when the copy is returned. The due date is calculated from the loan date and the copy's loan period.
9. Customers can **reserve** a specific copy for a future date. A reservation is represented as a loan with a future loan date.
10. A copy cannot be loaned twice for the same period, a customer cannot exceed the user group limit, and a customer must be old enough for the medium.
11. **Reminders** for overdue loans, with the customer's contact data, can be created at any time.

Customers and contributors are both **persons** (first, middle and last name, date of birth). Only Swiss addresses and phone numbers are supported.

## 2. ER model

![Library ER diagram](library_er_diagram.png)

The ER model consists of 14 entity types, including subtypes, three binary many-to-many (N:M) relationships and one ternary relationship.

The model uses the notation introduced in the Database Technologies lectures. Disjoint specializations are indicated by "d", while double lines represent total participation.

### Design decisions

The main design decisions and their rationale are described below.

| Decision | Reason |
|---|---|
| Disjoint specializations Person → Customer / Contributor and Medium → Book / Audiobook / Movie | Shared attributes are stored once in the supertype, while specific attributes are stored in the respective subtype |
| Ternary `participates_in` (Contributor, Medium, Role) | A contributor always takes part in a medium in a specific role |
| Loan period on `Copy`, not `Medium` | Copies of the same medium can have different loan periods |
| `Loan_id` as key of `loan_of` | A customer can borrow the same copy several times |
| `Due_date` derived | Calculated from the loan date and the copy's loan period to avoid redundant storage of the due date |
| No separate reservation or reminder entity | Reservations are represented as future loans, while reminders are generated through a query on overdue loans. This reduces model complexity at the cost of flexibility |

## 3. Relational model

The ER model was translated into a relational database implemented in MySQL. The database consists of 18 tables, including four relationship tables. Primary keys, foreign keys and additional constraints are used to represent relationships and maintain data integrity.

The complete SQL DDL is provided in [`sql/01_schema.sql`](../sql/01_schema.sql).

### Implementation and design decisions

| Topic | Implementation |
|---|---|
| Specializations | Each subtype has its own table with a primary key that references the supertype. Disjointness is enforced using discriminator columns (`person_type`, `medium_type`), `CHECK` constraints and composite foreign keys. |
| 1:N relationships | Implemented using foreign keys on the N side of the relationship. |
| 1:1 relationship `has_address` | A mandatory foreign key with a `UNIQUE` constraint on `library_branch.fk_address` prevents multiple libraries from referencing the same address. |
| N:M and ternary relationships | Implemented using the relationship tables `loan`, `participation`, `publishes` and `medium_subject`. |
| Table naming | The entity Library is implemented as `library_branch` to avoid conflicts with reserved SQL keywords. |
| Additional constraints | The schema contains 19 `CHECK` constraints, including checks for postcode ranges, phone and email formats, ISBN-13 format, minimum age, positive loan periods, page counts, runtimes and valid return dates. |
| Uniqueness | `UNIQUE` constraints prevent duplicate values in selected columns, including email addresses, ISBNs, ISANs and names of user groups, roles and subject areas. |
| Referential integrity | `ON DELETE CASCADE` is used only for selected foreign keys in `participation`, `publishes` and `medium_subject`. Loan records are not deleted through cascading operations. |
| View `v_loan_status` | Calculates the due date and determines the current loan status: Returned, Reserved, Active or Overdue. |
| Trigger `trg_loan_before_insert` | Validates borrowing limits, minimum age and overlapping open loans or reservations when a loan is inserted, subject to the limitations described below. |
| Attribute domains | Language, epoch, country of origin, copy format and resolution are implemented using `ENUM` values instead of separate lookup tables. |

### Mapping of relationships

| ER relationship | Relational table | Primary key |
|---|---|---|
| `loan_of` | `loan` | `loan_id` |
| `participates_in` | `participation` | (`fk_contributor`, `fk_medium`, `fk_role`) |
| `publishes` | `publishes` | (`fk_publisher`, `fk_medium`) |
| `has_subject` | `medium_subject` | (`fk_medium`, `fk_subject_area`) |

The surrogate primary key `loan_id` allows the same customer to borrow the same copy multiple times. Composite primary keys prevent duplicate associations in the other relationship tables.

### Known limitations

The following limitations clarify the scope of the current implementation:

- **Loan validation:** The trigger validates newly inserted loans but does not check subsequent updates to existing loans.
- **Reservations:** A reservation represents a future loan of a specific copy. Waiting queues and automatic allocation of the next available copy are not supported. An uncollected reservation automatically becomes Active and subsequently Overdue.
- **Historical loans:** Loans inserted with a return date skip the borrowing limit and overlap checks. The overlap check also excludes previously returned loans.
- **Total specialization:** Although disjointness is enforced, a person or medium can exist without a corresponding subtype record.
- **Mandatory associations:** The database does not enforce that every medium has at least one publisher and subject area.
- **Optional attributes:** Selected attributes allow `NULL` values, permitting incomplete person and media records.
- **Copy formats:** Compatibility between a copy's format and its medium type is not enforced.
- **Due date calculation:** Changing a copy's loan period also affects the calculated due dates of existing loans.
- **Flexibility:** Adding new `ENUM` values requires a schema modification. Addresses and phone numbers are limited to Switzerland.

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

### Database modelling

This project helped us understand how business requirements can be translated into an ER model and subsequently into a relational database. One of the main challenges was implementing specializations while maintaining data integrity. Using a discriminator column together with composite foreign keys allowed us to enforce disjointness between subtypes. However, total specialization remains a limitation of our implementation.

### Data integrity and business rules

The implementation showed us the importance of distinguishing between simple constraints and more complex business rules. While `CHECK` constraints and foreign keys are suitable for many validation requirements, rules such as borrowing limits, minimum age and overlapping loans require information from multiple rows or tables. We therefore implemented a trigger to validate new loans. Using a view to calculate due dates and loan statuses also reduces redundant data storage.

### Design decisions and trade-offs

To keep the project manageable, we deliberately limited the system to Swiss addresses and phone numbers, used `ENUM` values for selected attributes and represented reservations as future loans. Reminders are generated through a query rather than stored separately. These decisions simplified the database structure but also reduced its flexibility. For example, adding new `ENUM` values requires a schema change, and reservations do not support waiting queues.

### Future improvements

With more time, we would replace selected `ENUM` values with lookup tables, extend the validation of existing loans, enforce total specialization and introduce a separate reservation system with waiting queues. Additional functionality, such as overdue fees, could further improve the system.

Overall, the project demonstrated how conceptual modelling, relational design, SQL queries and database constraints work together to support real-world business requirements.
