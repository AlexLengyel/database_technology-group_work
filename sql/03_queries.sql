-- Analytical queries for the library system. Run after 02_seed_data.sql.

USE library;


-- Q1: Loans per library and subject area.
-- Shows which subject areas are in demand at which location (helps to plan purchases).
-- A medium with two subject areas counts once for each.
SELECT
    lib.name AS library,
    sa.name AS subject_area,
    COUNT(*) AS loans,
    COUNT(DISTINCT l.fk_customer) AS distinct_customers
FROM loan AS l
INNER JOIN copy AS c ON l.fk_copy = c.copy_id
INNER JOIN library AS lib ON c.fk_library = lib.library_id
INNER JOIN medium_subject AS ms ON c.fk_medium = ms.fk_medium
INNER JOIN subject_area AS sa ON ms.fk_subject_area = sa.subject_id
WHERE l.loan_date <= CURRENT_DATE  -- exclude reservations
GROUP BY lib.name, sa.name
ORDER BY lib.name ASC, loans DESC;


-- Q2: Popular media (HAVING).
-- Media loaned at least 3 times, with how many copies exist.
-- Many loans per copy suggests buying another copy.
SELECT
    m.title,
    m.medium_type,
    COUNT(l.loan_id) AS loans,
    COUNT(DISTINCT c.copy_id) AS copies,
    ROUND(COUNT(l.loan_id) / COUNT(DISTINCT c.copy_id), 1) AS loans_per_copy
FROM medium AS m
INNER JOIN copy AS c ON m.medium_id = c.fk_medium
LEFT JOIN loan AS l ON c.copy_id = l.fk_copy AND l.loan_date <= CURRENT_DATE
GROUP BY m.medium_id, m.title, m.medium_type
HAVING COUNT(l.loan_id) >= 3
ORDER BY loans_per_copy DESC;


-- Q3: Reminder list (callbacks).
-- All overdue loans with the customer's contact data. Can be run at any time.
SELECT
    p.first_name,
    p.last_name,
    cu.email,
    cu.phone_number,
    m.title,
    lib.name AS library,
    ls.due_date,
    DATEDIFF(CURRENT_DATE, ls.due_date) AS days_overdue
FROM v_loan_status AS ls
INNER JOIN customer AS cu ON ls.fk_customer = cu.fk_person
INNER JOIN person AS p ON cu.fk_person = p.person_id
INNER JOIN copy AS c ON ls.fk_copy = c.copy_id
INNER JOIN medium AS m ON c.fk_medium = m.medium_id
INNER JOIN library AS lib ON c.fk_library = lib.library_id
WHERE ls.status = 'Overdue'
ORDER BY days_overdue DESC;


-- Q4: Loan behaviour per user group and medium type.
-- Average loan duration of returned loans, and how many loans were returned late.
SELECT
    ug.name AS user_group,
    m.medium_type,
    COUNT(*) AS returned_loans,
    ROUND(AVG(DATEDIFF(ls.return_date, ls.loan_date)), 1) AS avg_days_kept,
    SUM(CASE WHEN ls.return_date > ls.due_date THEN 1 ELSE 0 END) AS returned_late
FROM v_loan_status AS ls
INNER JOIN customer AS cu ON ls.fk_customer = cu.fk_person
INNER JOIN user_group AS ug ON cu.fk_user_group = ug.group_id
INNER JOIN copy AS c ON ls.fk_copy = c.copy_id
INNER JOIN medium AS m ON c.fk_medium = m.medium_id
WHERE ls.status = 'Returned'
GROUP BY ug.name, m.medium_type
ORDER BY ug.name, m.medium_type;


-- Q5: Most borrowed contributors per role (HAVING).
-- Uses the ternary relationship participation (contributor x medium x role).
SELECT
    CONCAT(p.first_name, ' ', p.last_name) AS contributor,
    r.role_name AS role,
    COUNT(DISTINCT pa.fk_medium) AS media,
    COUNT(l.loan_id) AS loans
FROM participation AS pa
INNER JOIN person AS p ON pa.fk_contributor = p.person_id
INNER JOIN role AS r ON pa.fk_role = r.role_id
INNER JOIN copy AS c ON pa.fk_medium = c.fk_medium
INNER JOIN loan AS l ON c.copy_id = l.fk_copy AND l.loan_date <= CURRENT_DATE
GROUP BY p.person_id, p.first_name, p.last_name, r.role_name
HAVING COUNT(l.loan_id) >= 2
ORDER BY loans DESC, contributor ASC;


-- Q6: Current loan quota of customers with open loans or reservations.
-- Open loans and reservations compared with the limit of the user group.
SELECT
    CONCAT(p.first_name, ' ', p.last_name) AS customer,
    ug.name AS user_group,
    ug.max_loans,
    SUM(CASE WHEN ls.status IN ('Active', 'Overdue') THEN 1 ELSE 0 END) AS open_loans,
    SUM(CASE WHEN ls.status = 'Reserved' THEN 1 ELSE 0 END) AS reservations,
    ug.max_loans - COUNT(*) AS remaining
FROM customer AS cu
INNER JOIN person AS p ON cu.fk_person = p.person_id
INNER JOIN user_group AS ug ON cu.fk_user_group = ug.group_id
INNER JOIN v_loan_status AS ls ON cu.fk_person = ls.fk_customer
WHERE ls.status <> 'Returned'
GROUP BY cu.fk_person, p.first_name, p.last_name, ug.name, ug.max_loans
ORDER BY remaining;
