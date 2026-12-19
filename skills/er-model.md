# ER model

Transcription of `docs/library_er_diagram.png` (final, do not change).
How it maps to tables: `relational-model.md`.

## Entities

| Entity | Attributes (PK first) | Notes |
|---|---|---|
| Person | Person_id, First_name, Middle_name, Last_name, Date_of_birth | Supertype, disjoint → Customer, Contributor |
| Customer | Phone_number, Email | is-a Person |
| Contributor | Country_of_origin | is-a Person (author, narrator, director, …) |
| Address | Address_id, Address_line_1, Address_line_2, Postcode, City | |
| Library | Library_id, Name | |
| User_group | Group_id, Name, Max_loans | |
| Role | Role_id, Role_name | Role of a contributor on a medium |
| Copy | Copy_id, Loan_days, Format | Lendable copy of a medium |
| Medium | Medium_id, Title, Language, Epoch, Publication_date, Required_age | Supertype, disjoint → Book, Audiobook, Movie |
| Book | ISBN, Number_of_pages_printed_version | is-a Medium |
| Audiobook | ISBN, Runtime | is-a Medium |
| Movie | ISAN, Runtime, Resolution | is-a Medium |
| Publisher | Publisher_id, Name | |
| Subject_area | Subject_id, Name | |

14 entity types (incl. subtypes); the brief requires 8.

## Relationships

| Relationship | Between | Cardinality | Notes |
|---|---|---|---|
| lives_in | Address – Customer | 1 : N | |
| has_address | Address – Library | 1 : 1 | |
| belongs_to | User_group – Customer | 1 : N | |
| loan_of | Customer – Copy | N : M | Loan_id, Loan_date, Due_date (derived = Loan_date + Copy.Loan_days), Return_date |
| participates_in | Contributor – Medium – Role | N : M | Ternary; partial participation of Role |
| publishes | Medium – Publisher | M : N | |
| has_subject | Medium – Subject_area | M : N | |
| has_copy | Medium – Copy | 1 : N | |
| owns_copy | Library – Copy | 1 : N | |

4 N:M relationships; the brief requires 1.

Not in the diagram: reservations and reminders. They are covered by `loan` (see `relational-model.md` → Loans).
