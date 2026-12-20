-- Mock (test) data for the library system. Run after 01_schema.sql.
-- IDs are set explicitly so the foreign keys are easy to follow.
-- Loan dates are relative to CURRENT_DATE, so the data always contains
-- returned, active, overdue and reserved loans, whenever it is loaded.
-- Narrators "Thomas Weber" and "Laura Schmid", all customers, ISBNs and ISANs are fictional.

USE library_system;

INSERT INTO user_group (group_id, name, max_loans) VALUES
    (1, 'Adult', 10),
    (2, 'Student', 5),
    (3, 'Child', 3);

INSERT INTO address (address_id, address_line_1, address_line_2, postcode, city) VALUES
    (1, 'Hauptstrasse 5', NULL, 5200, 'Brugg'),
    (2, 'Bahnhofstrasse 6', 'Campus', 5210, 'Windisch'),
    (3, 'Graben 15', NULL, 5000, 'Aarau'),
    (4, 'Rosenweg 12', NULL, 5200, 'Brugg'),
    (5, 'Seestrasse 101', 'Wohnung 3', 8002, 'Zürich'),
    (6, 'Industriestrasse 8', NULL, 5210, 'Windisch'),
    (7, 'Kirchgasse 2', NULL, 5000, 'Aarau'),
    (8, 'Lindenhof 4', NULL, 5400, 'Baden');

INSERT INTO library_branch (library_id, name, fk_address) VALUES
    (1, 'Stadtbibliothek Brugg', 1),
    (2, 'Campusbibliothek Windisch', 2),
    (3, 'Stadtbibliothek Aarau', 3);

INSERT INTO role (role_id, role_name) VALUES
    (1, 'Author'),
    (2, 'Narrator'),
    (3, 'Director'),
    (4, 'Translator');

INSERT INTO publisher (publisher_id, name) VALUES
    (1, 'Diogenes'),
    (2, 'Suhrkamp'),
    (3, 'Chilton Books'),
    (4, 'Tor Books'),
    (5, 'Der Hörverlag'),
    (6, 'Macmillan Audio'),
    (7, 'Warner Bros.'),
    (8, 'Legendary Pictures'),
    (9, 'CJ Entertainment');

INSERT INTO subject_area (subject_id, name) VALUES
    (1, 'Crime'),
    (2, 'Literary Fiction'),
    (3, 'Sci-Fi'),
    (4, 'Thriller'),
    (5, 'Drama');

-- Persons: 1-6 customers, 7-15 contributors
INSERT INTO person (person_id, first_name, middle_name, last_name, date_of_birth, person_type) VALUES
    (1, 'Anna', NULL, 'Meier', '1990-04-12', 'Customer'),
    (2, 'Luca', 'Marco', 'Rossi', '2001-09-30', 'Customer'),
    (3, 'Sara', NULL, 'Keller', '2003-01-18', 'Customer'),
    (4, 'Noah', NULL, 'Brunner', '2012-03-14', 'Customer'),
    (5, 'Mia', 'Sophie', 'Frei', '1978-11-02', 'Customer'),
    (6, 'Elias', NULL, 'Huber', '1985-07-21', 'Customer'),
    (7, 'Friedrich', NULL, 'Dürrenmatt', '1921-01-05', 'Contributor'),
    (8, 'Max', NULL, 'Frisch', '1911-05-15', 'Contributor'),
    (9, 'Frank', 'Patrick', 'Herbert', '1920-10-08', 'Contributor'),
    (10, 'Cixin', NULL, 'Liu', '1963-06-23', 'Contributor'),
    (11, 'Ken', NULL, 'Liu', NULL, 'Contributor'),
    (12, 'Thomas', NULL, 'Weber', '1970-02-10', 'Contributor'),
    (13, 'Laura', NULL, 'Schmid', '1982-08-05', 'Contributor'),
    (14, 'Denis', NULL, 'Villeneuve', '1967-10-03', 'Contributor'),
    (15, 'Joon-ho', NULL, 'Bong', '1969-09-14', 'Contributor');

INSERT INTO customer (fk_person, email, phone_number, fk_user_group, fk_address) VALUES
    (1, 'anna.meier@example.ch', '+41791234567', 1, 4),
    (2, 'luca.rossi@students.ch', '+41782345678', 2, 6),
    (3, 'sara.keller@students.ch', '+41763456789', 2, 7),
    (4, 'noah.brunner@example.ch', '+41754567890', 3, 4),
    (5, 'mia.frei@example.ch', '+41445678901', 1, 5),
    (6, 'elias.huber@example.ch', '+41566789012', 1, 8);

-- Canada (Villeneuve) is not in the ENUM, so his country stays NULL.
INSERT INTO contributor (fk_person, country_of_origin) VALUES
    (7, 'Switzerland'),
    (8, 'Switzerland'),
    (9, 'USA'),
    (10, 'China'),
    (11, 'USA'),
    (12, 'Switzerland'),
    (13, 'Germany'),
    (14, NULL),
    (15, 'South Korea');

INSERT INTO medium (medium_id, title, publication_date, epoch, required_age, language, medium_type) VALUES
    (1, 'Der Richter und sein Henker', '1952-01-01', 'Post-war', 0, 'German', 'Book'),
    (2, 'Homo faber', '1957-01-01', 'Post-war', 0, 'German', 'Book'),
    (3, 'Dune', '1965-08-01', 'Post-war', 0, 'English', 'Book'),
    (4, 'The Three-Body Problem', '2014-11-11', 'Contemporary', 0, 'English', 'Book'),
    (5, 'Homo faber', '2008-03-01', 'Post-war', 0, 'German', 'Audiobook'),
    (6, 'The Three-Body Problem', '2014-11-11', 'Contemporary', 0, 'English', 'Audiobook'),
    (7, 'Dune: Part One', '2021-09-03', 'Contemporary', 12, 'English', 'Movie'),
    (8, 'Parasite', '2019-05-30', 'Contemporary', 16, 'Korean', 'Movie');

INSERT INTO book (fk_medium, isbn, number_of_pages_printed_version) VALUES
    (1, '9783257000011', 160),
    (2, '9783518000022', 208),
    (3, '9780441000033', 612),
    (4, '9780765000044', 400);

INSERT INTO audiobook (fk_medium, isbn, runtime_minutes) VALUES
    (5, '9783867000055', 420),
    (6, '9781427000066', 820);

INSERT INTO movie (fk_medium, isan, resolution, runtime_minutes) VALUES
    (7, '0000-0001-A1B2-0000-X-0000-0000-Y', '4K 2160p', 155),
    (8, '0000-0002-C3D4-0000-Z-0000-0000-W', 'Full HD 1080p', 132);

INSERT INTO participation (fk_contributor, fk_medium, fk_role) VALUES
    (7, 1, 1),  -- Dürrenmatt, author
    (8, 2, 1),  -- Frisch, author
    (8, 5, 1),
    (12, 5, 2),  -- Weber, narrator
    (9, 3, 1),  -- Herbert, author
    (9, 7, 1),  -- Herbert, author of the novel behind the movie
    (14, 7, 3),  -- Villeneuve, director
    (10, 4, 1),  -- Liu Cixin, author
    (11, 4, 4),  -- Ken Liu, translator
    (10, 6, 1),
    (11, 6, 4),
    (13, 6, 2),  -- Schmid, narrator
    (15, 8, 3);  -- Bong, director

INSERT INTO publishes (fk_publisher, fk_medium) VALUES
    (1, 1), (2, 2), (3, 3), (4, 4), (5, 5), (6, 6),
    (7, 7), (8, 7),  -- co-produced movie: two publishers
    (9, 8);

INSERT INTO medium_subject (fk_medium, fk_subject_area) VALUES
    (1, 1), (1, 2),
    (2, 2),
    (3, 3),
    (4, 3),
    (5, 2),
    (6, 3),
    (7, 3),
    (8, 4), (8, 5);

-- Loan days: books 28, audiobooks 21, movies 7
INSERT INTO copy (copy_id, format, loan_days, fk_medium, fk_library) VALUES
    (1, 'Paperback', 28, 1, 1),
    (2, 'Paperback', 28, 1, 3),
    (3, 'Paperback', 28, 2, 1),
    (4, 'Hardcover', 28, 2, 2),
    (5, 'Paperback', 28, 3, 2),
    (6, 'ePub', 28, 3, 2),
    (7, 'Hardcover', 28, 4, 2),
    (8, 'Paperback', 28, 4, 3),
    (9, 'Audio CD', 21, 5, 1),
    (10, 'MP3', 21, 6, 2),
    (11, 'Blu-ray', 7, 7, 1),
    (12, 'DVD', 7, 7, 3),
    (13, 'Blu-ray', 7, 8, 1),
    (14, 'DVD', 7, 8, 3);

-- Returned loans (history)
INSERT INTO loan (loan_id, fk_customer, fk_copy, loan_date, return_date) VALUES
    (1, 1, 1, CURRENT_DATE - INTERVAL 120 DAY, CURRENT_DATE - INTERVAL 100 DAY),
    (2, 2, 5, CURRENT_DATE - INTERVAL 110 DAY, CURRENT_DATE - INTERVAL 90 DAY),
    (3, 3, 7, CURRENT_DATE - INTERVAL 100 DAY, CURRENT_DATE - INTERVAL 80 DAY),
    (4, 5, 11, CURRENT_DATE - INTERVAL 95 DAY, CURRENT_DATE - INTERVAL 90 DAY),
    (5, 1, 13, CURRENT_DATE - INTERVAL 90 DAY, CURRENT_DATE - INTERVAL 86 DAY),
    (6, 6, 3, CURRENT_DATE - INTERVAL 80 DAY, CURRENT_DATE - INTERVAL 60 DAY),
    (7, 2, 7, CURRENT_DATE - INTERVAL 75 DAY, CURRENT_DATE - INTERVAL 40 DAY),  -- returned late
    (8, 4, 11, CURRENT_DATE - INTERVAL 70 DAY, CURRENT_DATE - INTERVAL 65 DAY),
    (9, 3, 10, CURRENT_DATE - INTERVAL 60 DAY, CURRENT_DATE - INTERVAL 45 DAY),
    (10, 5, 5, CURRENT_DATE - INTERVAL 55 DAY, CURRENT_DATE - INTERVAL 30 DAY),
    (11, 6, 13, CURRENT_DATE - INTERVAL 50 DAY, CURRENT_DATE - INTERVAL 45 DAY),
    (12, 2, 6, CURRENT_DATE - INTERVAL 40 DAY, CURRENT_DATE - INTERVAL 20 DAY);

-- Open loans: active and overdue
INSERT INTO loan (loan_id, fk_customer, fk_copy, loan_date) VALUES
    (13, 1, 7, CURRENT_DATE - INTERVAL 10 DAY),  -- active
    (14, 2, 5, CURRENT_DATE - INTERVAL 40 DAY),  -- overdue
    (15, 3, 11, CURRENT_DATE - INTERVAL 12 DAY),  -- overdue
    (16, 5, 9, CURRENT_DATE - INTERVAL 5 DAY),   -- active
    (17, 6, 13, CURRENT_DATE - INTERVAL 3 DAY),   -- active
    (18, 4, 3, CURRENT_DATE - INTERVAL 35 DAY),  -- overdue
    (19, 2, 8, CURRENT_DATE - INTERVAL 20 DAY);  -- active

-- Reservations: loans that start in the future
INSERT INTO loan (loan_id, fk_customer, fk_copy, loan_date) VALUES
    (20, 3, 7, CURRENT_DATE + INTERVAL 20 DAY),  -- after loan 13 is due
    (21, 1, 14, CURRENT_DATE + INTERVAL 2 DAY);
