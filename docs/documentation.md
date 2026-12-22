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
7. Each customer belongs to one **user group** (e.g. Adult, Student, Child), which sets the maximum number of open loans, including future reservations.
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

### Test data

The test data is provided in [`sql/02_mock_data.sql`](../sql/02_mock_data.sql).

The dataset represents a small library network and includes the following records:

| Record type | Quantity |
|---|---:|
| Libraries | 3 |
| Customers | 6 |
| Contributors | 9 |
| Media | 8 |
| Copies | 14 |
| Loans and reservations | 21 |

Loan dates are defined relative to `CURRENT_DATE`, ensuring that the dataset contains returned, active, overdue and reserved loans whenever it is loaded.

The dataset also includes different media types, user groups, contributor roles, publishers and subject areas to support meaningful analyses.

### SQL queries

The six analytical queries are provided in [`sql/03_queries.sql`](../sql/03_queries.sql).

They address practical questions that could support the administration of a public library network.

| Query | Business purpose | SQL techniques |
|---|---|---|
| Q1 | Analyse borrowing activity per library and subject area | Multiple joins, `COUNT`, `COUNT(DISTINCT ...)`, `GROUP BY` |
| Q2 | Identify popular media and potential demand for additional copies | `LEFT JOIN`, `COUNT`, `GROUP BY`, `HAVING` |
| Q3 | Generate reminders for overdue loans, including customer contact information | View, multiple joins, `DATEDIFF`, filtering |
| Q4 | Analyse average loan duration and late returns by user group and medium type | `AVG`, `SUM`, `CASE`, `GROUP BY` |
| Q5 | Identify frequently borrowed contributors by their role | Ternary relationship, multiple joins, `GROUP BY`, `HAVING` |
| Q6 | Determine the remaining borrowing quota of customers with open loans or reservations | View, `SUM`, `CASE`, `COUNT`, `GROUP BY` |

The queries demonstrate aggregation across multiple tables. Q2 and Q5 additionally use `HAVING` to filter aggregated results.

### Example query result

Q2 identifies media that have been borrowed at least three times, excluding future reservations. The number of loans per copy can help libraries identify media for which additional copies may be useful.

| Title | Medium type | Loans | Copies | Loans per copy |
|---|---|---:|---:|---:|
| Dune | Book | 4 | 2 | 2.0 |
| The Three-Body Problem | Book | 4 | 2 | 2.0 |
| Dune: Part One | Movie | 3 | 2 | 1.5 |
| Parasite | Movie | 3 | 2 | 1.5 |

The results indicate that Dune and The Three-Body Problem have the highest number of loans per copy in the test dataset.

### Trigger validation

The trigger `trg_loan_before_insert` enforces three business rules when new loans or reservations are inserted:

- Customers must not exceed the borrowing limit of their user group.
- Customers must meet the minimum age requirement of the medium.
- Copies must not be loaned or reserved for overlapping periods. Overdue copies remain unavailable.

The following test cases can be reproduced after loading the schema and mock data. Each test is designed to trigger a specific validation rule.

#### Test 1: Minimum age requirement

Customer 4 belongs to the Child user group and does not meet the minimum age requirement of 16 for Parasite (copy 14), when the test is run in December 2026.

```sql
INSERT INTO loan (fk_customer, fk_copy, loan_date)
VALUES (4, 14, CURRENT_DATE);
```

Expected error:

> Customer does not meet the required age for this medium.

#### Test 2: Overlapping loans

Copy 7 already has an active loan. Creating another loan for the same copy and an overlapping period must be rejected.

```sql
INSERT INTO loan (fk_customer, fk_copy, loan_date)
VALUES (5, 7, CURRENT_DATE);
```

Expected error:

> Copy is already loaned or reserved for this period.

#### Test 3: Overdue copy

Copy 5 has an overdue loan and must remain unavailable until it is returned.

```sql
INSERT INTO loan (fk_customer, fk_copy, loan_date)
VALUES (5, 5, CURRENT_DATE);
```

Expected error:

> Copy is already loaned or reserved for this period.

#### Test 4: Borrowing limit

Customer 4 belongs to the Child user group, which allows a maximum of three open loans or reservations. The mock data already contains one open loan for this customer.

The following statements temporarily create two additional loans before attempting a fourth loan.

```sql
START TRANSACTION;

INSERT INTO loan (fk_customer, fk_copy, loan_date)
VALUES (4, 1, CURRENT_DATE);

INSERT INTO loan (fk_customer, fk_copy, loan_date)
VALUES (4, 2, CURRENT_DATE);

INSERT INTO loan (fk_customer, fk_copy, loan_date)
VALUES (4, 4, CURRENT_DATE);

ROLLBACK;
```

Expected error for the third INSERT statement:

> Customer has reached the maximum number of loans of their user group.

The `ROLLBACK` statement removes the temporary test loans and restores the original dataset. If execution stops after the expected error, execute `ROLLBACK` separately.

All three trigger validation rules use SQLSTATE `45000` to reject invalid inserts with a descriptive error message.

### Reproducing the results

The SQL files must be executed in the following order on a MySQL server:

1. `sql/01_schema.sql` — creates the database, tables, constraints, view and trigger.
2. `sql/02_mock_data.sql` — populates the database with test data.
3. `sql/03_queries.sql` — executes the six analytical queries.

The trigger tests can then be executed individually to verify the implemented business rules.

### Final validation

The final SQL implementation was validated on a freshly created MySQL database on 22 December 2026.

- All three SQL scripts were executed successfully.
- All six analytical queries were executed successfully and their results were verified.
- All four documented trigger test cases passed.
- The overlapping historical loans on copy 5 were corrected by moving loan 10 fifteen days earlier, preserving its original loan duration and all query results.

The INSERT-only trigger remains a documented limitation and a potential future improvement.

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
