-- DDL for the library system (MySQL 8.0.16 or newer (tested on 8.0 and 26.7)).
-- Mirrors docs/library_er_diagram.png. Run the files in sql/ in numeric order.
-- Re-running this file drops and recreates the whole database.

DROP DATABASE IF EXISTS library_system;
CREATE DATABASE library_system;
USE library_system;


-- =====================================================================
-- Tables
-- =====================================================================

CREATE TABLE user_group (
    group_id INTEGER NOT NULL AUTO_INCREMENT,
    name VARCHAR(50) NOT NULL UNIQUE,
    max_loans SMALLINT NOT NULL CHECK (max_loans >= 0),
    CONSTRAINT PK_user_group PRIMARY KEY (group_id)
);

CREATE TABLE person (
    person_id INTEGER NOT NULL AUTO_INCREMENT,
    first_name VARCHAR(100) NOT NULL,
    middle_name VARCHAR(100),
    last_name VARCHAR(100) NOT NULL,
    date_of_birth DATE,
    -- Discriminator of the disjoint specialization
    person_type VARCHAR(11) NOT NULL CHECK (person_type IN ('Customer', 'Contributor')),
    CONSTRAINT PK_person PRIMARY KEY (person_id),
    CONSTRAINT UQ_person_type UNIQUE (person_id, person_type)  -- target of the subtype foreign keys
);

CREATE TABLE role (
    role_id INTEGER NOT NULL AUTO_INCREMENT,
    role_name VARCHAR(50) NOT NULL UNIQUE,  -- e.g. Author, Director, Narrator, Actor, Translator
    CONSTRAINT PK_role PRIMARY KEY (role_id)
);

CREATE TABLE address (
    address_id INTEGER NOT NULL AUTO_INCREMENT,
    address_line_1 VARCHAR(150) NOT NULL,
    address_line_2 VARCHAR(150),
    postcode SMALLINT NOT NULL CHECK (postcode BETWEEN 1000 AND 9999),  -- Swiss postcodes only
    city VARCHAR(100) NOT NULL,
    CONSTRAINT PK_address PRIMARY KEY (address_id)
);

CREATE TABLE publisher (
    publisher_id INTEGER NOT NULL AUTO_INCREMENT,
    name VARCHAR(150) NOT NULL,
    CONSTRAINT PK_publisher PRIMARY KEY (publisher_id)
);

CREATE TABLE subject_area (
    subject_id INTEGER NOT NULL AUTO_INCREMENT,
    name VARCHAR(100) NOT NULL UNIQUE,  -- e.g. Fantasy, Sci-Fi, Crime, Thriller
    CONSTRAINT PK_subject_area PRIMARY KEY (subject_id)
);

CREATE TABLE medium (
    medium_id INTEGER NOT NULL AUTO_INCREMENT,
    title VARCHAR(255) NOT NULL,
    publication_date DATE,
    -- Limitation of the project scope. In reality we would create another table.
    epoch ENUM(
        'Antiquity',         -- until ~500
        'Middle Ages',       -- ~500-1500
        'Renaissance',       -- ~1400-1600
        'Baroque',           -- ~1600-1720
        'Enlightenment',     -- ~1720-1800
        'Storm and Stress',  -- ~1765-1785
        'Classicism',        -- ~1786-1805 (Weimar Classicism)
        'Romanticism',       -- ~1795-1840
        'Realism',           -- ~1848-1890
        'Naturalism',        -- ~1880-1900
        'Modernism',         -- ~1900-1945
        'Post-war',          -- ~1945-1970
        'Postmodernism',     -- ~1970-2000
        'Contemporary',      -- ~2000-today
        'Other'
    ),
    required_age TINYINT NOT NULL DEFAULT 0 CHECK (required_age BETWEEN 0 AND 18),
    -- Limitation of the project scope. In reality we would create another table.
    language ENUM(
        'German', 'French', 'Italian', 'Romansh', 'English', 'Spanish', 'Portuguese',
        'Russian', 'Chinese', 'Japanese', 'Korean', 'Arabic', 'Hindi', 'Turkish',
        'Dutch', 'Polish', 'Swedish', 'Greek', 'Latin', 'Other'
    ) NOT NULL,
    -- Discriminator of the disjoint specialization
    medium_type VARCHAR(9) NOT NULL CHECK (medium_type IN ('Book', 'Audiobook', 'Movie')),
    CONSTRAINT PK_medium PRIMARY KEY (medium_id),
    CONSTRAINT UQ_medium_type UNIQUE (medium_id, medium_type)  -- target of the subtype foreign keys
);

CREATE TABLE customer (
    fk_person INTEGER NOT NULL,
    email VARCHAR(254) NOT NULL UNIQUE CHECK (email LIKE '_%@_%._%'),
    phone_number VARCHAR(12) NOT NULL CHECK (phone_number REGEXP '^\\+41[0-9]{9}$'),  -- Swiss numbers only
    fk_user_group INTEGER NOT NULL,
    fk_address INTEGER NOT NULL,
    person_type VARCHAR(11) NOT NULL DEFAULT 'Customer' CHECK (person_type = 'Customer'),
    CONSTRAINT PK_customer PRIMARY KEY (fk_person),
    CONSTRAINT FK_customer_person FOREIGN KEY (fk_person, person_type) REFERENCES person (person_id, person_type),
    CONSTRAINT FK_customer_user_group FOREIGN KEY (fk_user_group) REFERENCES user_group (group_id),
    CONSTRAINT FK_customer_address FOREIGN KEY (fk_address) REFERENCES address (address_id)
);

CREATE TABLE contributor (
    fk_person INTEGER NOT NULL,
    -- Limitation of the project scope. In reality we would create another table.
    country_of_origin ENUM(
        'Germany', 'Switzerland', 'USA', 'Russia', 'Austria', 'Italy', 'France',
        'Hungary', 'China', 'South Korea', 'Japan', 'Australia', 'Greece', 'India'
    ),
    person_type VARCHAR(11) NOT NULL DEFAULT 'Contributor' CHECK (person_type = 'Contributor'),
    CONSTRAINT PK_contributor PRIMARY KEY (fk_person),
    CONSTRAINT FK_contributor_person FOREIGN KEY (fk_person, person_type) REFERENCES person (person_id, person_type)
);

-- ER entity Library. Not named library: LIBRARY is a reserved word since MySQL 9.4.
CREATE TABLE library_branch (
    library_id INTEGER NOT NULL AUTO_INCREMENT,
    name VARCHAR(100) NOT NULL,
    fk_address INTEGER NOT NULL UNIQUE,  -- UNIQUE makes has_address 1:1
    CONSTRAINT PK_library_branch PRIMARY KEY (library_id),
    CONSTRAINT FK_library_branch_address FOREIGN KEY (fk_address) REFERENCES address (address_id)
);

CREATE TABLE copy (
    copy_id INTEGER NOT NULL AUTO_INCREMENT,
    -- Limitation of the project scope. In reality we would create another table.
    format ENUM(
        'Hardcover', 'Paperback', 'ePub', 'PDF',     -- book
        'Audio CD', 'MP3', 'FLAC', 'WAV',            -- audiobook
        'DVD', 'Blu-ray', 'MP4', 'M4V', 'MKV'        -- movie
    ) NOT NULL,
    loan_days SMALLINT NOT NULL CHECK (loan_days > 0),
    fk_medium INTEGER NOT NULL,
    fk_library INTEGER NOT NULL,
    CONSTRAINT PK_copy PRIMARY KEY (copy_id),
    CONSTRAINT FK_copy_medium FOREIGN KEY (fk_medium) REFERENCES medium (medium_id),
    CONSTRAINT FK_copy_library_branch FOREIGN KEY (fk_library) REFERENCES library_branch (library_id)
);

-- A loan with a loan_date in the future is a reservation.
-- due_date is derived (loan_date + copy.loan_days), see view v_loan_status.
CREATE TABLE loan (
    loan_id INTEGER NOT NULL AUTO_INCREMENT,
    fk_customer INTEGER NOT NULL,
    fk_copy INTEGER NOT NULL,
    loan_date DATE NOT NULL DEFAULT (CURRENT_DATE),
    return_date DATE,
    CONSTRAINT PK_loan PRIMARY KEY (loan_id),
    CONSTRAINT CHK_loan_dates CHECK (return_date >= loan_date),
    CONSTRAINT FK_loan_customer FOREIGN KEY (fk_customer) REFERENCES customer (fk_person),
    CONSTRAINT FK_loan_copy FOREIGN KEY (fk_copy) REFERENCES copy (copy_id)
);

CREATE TABLE participation (
    fk_contributor INTEGER NOT NULL,
    fk_medium INTEGER NOT NULL,
    fk_role INTEGER NOT NULL,
    CONSTRAINT PK_participation PRIMARY KEY (fk_contributor, fk_medium, fk_role),
    CONSTRAINT FK_participation_contributor FOREIGN KEY (fk_contributor) REFERENCES contributor (fk_person) ON DELETE CASCADE,
    CONSTRAINT FK_participation_medium FOREIGN KEY (fk_medium) REFERENCES medium (medium_id) ON DELETE CASCADE,
    CONSTRAINT FK_participation_role FOREIGN KEY (fk_role) REFERENCES role (role_id)
);

CREATE TABLE publishes (
    fk_publisher INTEGER NOT NULL,
    fk_medium INTEGER NOT NULL,
    CONSTRAINT PK_publishes PRIMARY KEY (fk_publisher, fk_medium),
    CONSTRAINT FK_publishes_publisher FOREIGN KEY (fk_publisher) REFERENCES publisher (publisher_id) ON DELETE CASCADE,
    CONSTRAINT FK_publishes_medium FOREIGN KEY (fk_medium) REFERENCES medium (medium_id) ON DELETE CASCADE
);

CREATE TABLE medium_subject (
    fk_medium INTEGER NOT NULL,
    fk_subject_area INTEGER NOT NULL,
    CONSTRAINT PK_medium_subject PRIMARY KEY (fk_medium, fk_subject_area),
    CONSTRAINT FK_medium_subject_medium FOREIGN KEY (fk_medium) REFERENCES medium (medium_id) ON DELETE CASCADE,
    CONSTRAINT FK_medium_subject_subject_area FOREIGN KEY (fk_subject_area) REFERENCES subject_area (subject_id) ON DELETE CASCADE
);

CREATE TABLE book (
    fk_medium INTEGER NOT NULL,
    isbn CHAR(13) UNIQUE CHECK (isbn REGEXP '^[0-9]{13}$'),  -- ISBN-13
    number_of_pages_printed_version INTEGER CHECK (number_of_pages_printed_version > 0),
    medium_type VARCHAR(9) NOT NULL DEFAULT 'Book' CHECK (medium_type = 'Book'),
    CONSTRAINT PK_book PRIMARY KEY (fk_medium),
    CONSTRAINT FK_book_medium FOREIGN KEY (fk_medium, medium_type) REFERENCES medium (medium_id, medium_type)
);

CREATE TABLE audiobook (
    fk_medium INTEGER NOT NULL,
    isbn CHAR(13) UNIQUE CHECK (isbn REGEXP '^[0-9]{13}$'),  -- ISBN-13
    runtime_minutes INTEGER CHECK (runtime_minutes > 0),
    medium_type VARCHAR(9) NOT NULL DEFAULT 'Audiobook' CHECK (medium_type = 'Audiobook'),
    CONSTRAINT PK_audiobook PRIMARY KEY (fk_medium),
    CONSTRAINT FK_audiobook_medium FOREIGN KEY (fk_medium, medium_type) REFERENCES medium (medium_id, medium_type)
);

CREATE TABLE movie (
    fk_medium INTEGER NOT NULL,
    isan VARCHAR(40) UNIQUE,
    -- Limitation of the project scope. In reality we would create another table.
    resolution ENUM('SD 480p', 'HD 720p', 'Full HD 1080p', '4K 2160p', '8K 4320p'),
    runtime_minutes INTEGER CHECK (runtime_minutes > 0),
    medium_type VARCHAR(9) NOT NULL DEFAULT 'Movie' CHECK (medium_type = 'Movie'),
    CONSTRAINT PK_movie PRIMARY KEY (fk_medium),
    CONSTRAINT FK_movie_medium FOREIGN KEY (fk_medium, medium_type) REFERENCES medium (medium_id, medium_type)
);


-- =====================================================================
-- View: loan status with the derived due date
-- Used for reminders (overdue loans) and reservations (future loans).
-- =====================================================================

CREATE VIEW v_loan_status AS
SELECT
    loan.loan_id,
    loan.fk_customer,
    loan.fk_copy,
    loan.loan_date,
    DATE_ADD(loan.loan_date, INTERVAL copy.loan_days DAY) AS due_date,
    loan.return_date,
    CASE
        WHEN loan.return_date IS NOT NULL THEN 'Returned'
        WHEN loan.loan_date > CURRENT_DATE THEN 'Reserved'
        WHEN DATE_ADD(loan.loan_date, INTERVAL copy.loan_days DAY) < CURRENT_DATE THEN 'Overdue'
        ELSE 'Active'
    END AS status
FROM loan
INNER JOIN copy ON loan.fk_copy = copy.copy_id;


-- =====================================================================
-- Trigger: business rules for new loans and reservations
-- SIGNAL SQLSTATE '45000' rejects the insert with an error message.
-- =====================================================================

DELIMITER //

-- Rules RF01 and RF03 off for the trigger: NEW is the inserted row, and the DECLAREd names are local variables, not columns.
-- noqa: disable=RF01,RF03

CREATE TRIGGER trg_loan_before_insert
BEFORE INSERT ON loan
FOR EACH ROW
BEGIN
    DECLARE group_max_loans SMALLINT;
    DECLARE open_loan_count INTEGER;
    DECLARE medium_min_age TINYINT;
    DECLARE customer_birth_date DATE;
    DECLARE new_due_date DATE;

    -- 1) A customer may not exceed the max_loans of their user group
    --    (open loans and reservations both count).
    SELECT user_group.max_loans INTO group_max_loans
    FROM customer
    INNER JOIN user_group ON customer.fk_user_group = user_group.group_id
    WHERE customer.fk_person = NEW.fk_customer;

    SELECT COUNT(*) INTO open_loan_count
    FROM loan
    WHERE
        loan.fk_customer = NEW.fk_customer
        AND loan.return_date IS NULL;

    IF NEW.return_date IS NULL AND open_loan_count >= group_max_loans THEN
        SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'Customer has reached the maximum number of loans of their user group.';
    END IF;

    -- 2) The customer must be old enough for the medium.
    SELECT medium.required_age INTO medium_min_age
    FROM copy
    INNER JOIN medium ON copy.fk_medium = medium.medium_id
    WHERE copy.copy_id = NEW.fk_copy;

    SELECT person.date_of_birth INTO customer_birth_date
    FROM person
    WHERE person.person_id = NEW.fk_customer;

    IF
        medium_min_age > 0
        AND (
            customer_birth_date IS NULL
            OR TIMESTAMPDIFF(YEAR, customer_birth_date, NEW.loan_date) < medium_min_age
        )
    THEN
        SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'Customer does not meet the required age for this medium.';
    END IF;

    -- 3) The copy must be free for the whole loan period
    --    (no overlap with another open loan or reservation of the same copy).
    --    An overdue loan always blocks the copy: it has not been returned yet.
    SELECT DATE_ADD(NEW.loan_date, INTERVAL copy.loan_days DAY) INTO new_due_date
    FROM copy
    WHERE copy.copy_id = NEW.fk_copy;

    IF NEW.return_date IS NULL AND EXISTS (
        SELECT 1
        FROM v_loan_status AS loan_status
        WHERE
            loan_status.fk_copy = NEW.fk_copy
            AND loan_status.return_date IS NULL
            AND loan_status.loan_date <= new_due_date
            AND (loan_status.due_date >= NEW.loan_date OR loan_status.status = 'Overdue')
    ) THEN
        SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'Copy is already loaned or reserved for this period.';
    END IF;
END//
-- noqa: enable=RF01,RF03

DELIMITER ;
