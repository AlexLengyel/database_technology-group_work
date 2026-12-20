-- Analytical queries for the library system. Run after 02_mock_data.sql.

USE library_system;


-- Q1: Loans per library and subject area.
-- Shows which subject areas are in demand at which location (helps to plan purchases).
-- A medium with two subject areas counts once for each.
SELECT
    library_branch.name AS library_name,
    subject_area.name AS subject_area,
    COUNT(*) AS loans,
    COUNT(DISTINCT loan.fk_customer) AS distinct_customers
FROM loan
INNER JOIN copy ON loan.fk_copy = copy.copy_id
INNER JOIN library_branch ON copy.fk_library = library_branch.library_id
INNER JOIN medium_subject ON copy.fk_medium = medium_subject.fk_medium
INNER JOIN subject_area ON medium_subject.fk_subject_area = subject_area.subject_id
WHERE loan.loan_date <= CURRENT_DATE  -- exclude reservations
GROUP BY library_branch.name, subject_area.name
ORDER BY library_branch.name ASC, loans DESC;


-- Q2: Popular media (HAVING).
-- Media loaned at least 3 times, with how many copies exist.
-- Many loans per copy suggests buying another copy.
SELECT
    medium.title,
    medium.medium_type,
    COUNT(loan.loan_id) AS loans,
    COUNT(DISTINCT copy.copy_id) AS copies,
    ROUND(COUNT(loan.loan_id) / COUNT(DISTINCT copy.copy_id), 1) AS loans_per_copy
FROM medium
INNER JOIN copy ON medium.medium_id = copy.fk_medium
LEFT JOIN loan ON copy.copy_id = loan.fk_copy AND loan.loan_date <= CURRENT_DATE
GROUP BY medium.medium_id, medium.title, medium.medium_type
HAVING COUNT(loan.loan_id) >= 3
ORDER BY loans_per_copy DESC;


-- Q3: Reminder list (callbacks).
-- All overdue loans with the customer's contact data. Can be run at any time.
SELECT
    person.first_name,
    person.last_name,
    customer.email,
    customer.phone_number,
    medium.title,
    library_branch.name AS library_name,
    loan_status.due_date,
    DATEDIFF(CURRENT_DATE, loan_status.due_date) AS days_overdue
FROM v_loan_status AS loan_status
INNER JOIN customer ON loan_status.fk_customer = customer.fk_person
INNER JOIN person ON customer.fk_person = person.person_id
INNER JOIN copy ON loan_status.fk_copy = copy.copy_id
INNER JOIN medium ON copy.fk_medium = medium.medium_id
INNER JOIN library_branch ON copy.fk_library = library_branch.library_id
WHERE loan_status.status = 'Overdue'
ORDER BY days_overdue DESC;


-- Q4: Loan behaviour per user group and medium type.
-- Average loan duration of returned loans, and how many loans were returned late.
SELECT
    user_group.name AS user_group,
    medium.medium_type,
    COUNT(*) AS returned_loans,
    ROUND(AVG(DATEDIFF(loan_status.return_date, loan_status.loan_date)), 1) AS avg_days_kept,
    SUM(CASE WHEN loan_status.return_date > loan_status.due_date THEN 1 ELSE 0 END) AS returned_late
FROM v_loan_status AS loan_status
INNER JOIN customer ON loan_status.fk_customer = customer.fk_person
INNER JOIN user_group ON customer.fk_user_group = user_group.group_id
INNER JOIN copy ON loan_status.fk_copy = copy.copy_id
INNER JOIN medium ON copy.fk_medium = medium.medium_id
WHERE loan_status.status = 'Returned'
GROUP BY user_group.name, medium.medium_type
ORDER BY user_group.name, medium.medium_type;


-- Q5: Most borrowed contributors per role (HAVING).
-- Uses the ternary relationship participation (contributor x medium x role).
SELECT
    CONCAT(person.first_name, ' ', person.last_name) AS contributor,
    role.role_name AS role,
    COUNT(DISTINCT participation.fk_medium) AS media,
    COUNT(loan.loan_id) AS loans
FROM participation
INNER JOIN person ON participation.fk_contributor = person.person_id
INNER JOIN role ON participation.fk_role = role.role_id
INNER JOIN copy ON participation.fk_medium = copy.fk_medium
INNER JOIN loan ON copy.copy_id = loan.fk_copy AND loan.loan_date <= CURRENT_DATE
GROUP BY person.person_id, person.first_name, person.last_name, role.role_name
HAVING COUNT(loan.loan_id) >= 2
ORDER BY loans DESC, contributor ASC;


-- Q6: Current loan quota of customers with open loans or reservations.
-- Open loans and reservations compared with the limit of the user group.
SELECT
    CONCAT(person.first_name, ' ', person.last_name) AS customer,
    user_group.name AS user_group,
    user_group.max_loans,
    SUM(CASE WHEN loan_status.status IN ('Active', 'Overdue') THEN 1 ELSE 0 END) AS open_loans,
    SUM(CASE WHEN loan_status.status = 'Reserved' THEN 1 ELSE 0 END) AS reservations,
    user_group.max_loans - COUNT(*) AS remaining
FROM customer
INNER JOIN person ON customer.fk_person = person.person_id
INNER JOIN user_group ON customer.fk_user_group = user_group.group_id
INNER JOIN v_loan_status AS loan_status ON customer.fk_person = loan_status.fk_customer
WHERE loan_status.status <> 'Returned'
GROUP BY customer.fk_person, person.first_name, person.last_name, user_group.name, user_group.max_loans
ORDER BY remaining;
