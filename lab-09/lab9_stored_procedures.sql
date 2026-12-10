-- ============================================================================
-- Laboratory Work 9: Stored Procedures & User-Defined Functions (PL/pgSQL)
-- Course: CSE1301 Databases (CityBike Rental Network)
-- ============================================================================

-- ----------------------------------------------------------------------------
-- Part 1: Database Setup
-- ----------------------------------------------------------------------------

DROP TABLE IF EXISTS rentals, bikes, members, stations CASCADE;

CREATE TABLE stations (
    station_id   INT PRIMARY KEY,
    station_name VARCHAR(50) NOT NULL,
    city         VARCHAR(40) NOT NULL,
    capacity     INT NOT NULL
);

CREATE TABLE bikes (
    bike_id    INT PRIMARY KEY,
    model      VARCHAR(50) NOT NULL,
    station_id INT REFERENCES stations(station_id),
    daily_rate NUMERIC(8,2) NOT NULL
);

CREATE TABLE members (
    member_id INT PRIMARY KEY,
    full_name VARCHAR(60) NOT NULL,
    city      VARCHAR(40) NOT NULL,
    joined_on DATE NOT NULL
);

CREATE TABLE rentals (
    rental_id  INT PRIMARY KEY,
    member_id  INT REFERENCES members(member_id),
    bike_id    INT REFERENCES bikes(bike_id),
    start_date DATE NOT NULL,
    end_date   DATE,
    fee        NUMERIC(8,2)
);

INSERT INTO stations VALUES
 (10, 'Central Park', 'Almaty',   4),
 (20, 'Riverside',    'Almaty',   3),
 (30, 'Expo Gate',    'Astana',   5),
 (40, 'Old Town',     'Shymkent', 2),
 (50, 'Depot',        'Astana',   0);

INSERT INTO bikes VALUES
 (101, 'City Cruiser', 10,  4.50),
 (102, 'City Cruiser', 10,  4.50),
 (103, 'Mountain X',   20,  7.00),
 (104, 'Mountain X',   30,  7.00),
 (105, 'Road Sprint',  30,  9.25),
 (106, 'Folding Mini', 40,  3.75),
 (107, 'Cargo Hauler', 20, 12.00),
 (108, 'Road Sprint',  10,  9.25);

INSERT INTO members VALUES
 (1, 'Aisha Nurlanova', 'Almaty',   DATE '2023-03-14'),
 (2, 'Daniyar Serik',   'Almaty',   DATE '2023-07-02'),
 (3, 'Marta Kowalski',  'Astana',   DATE '2024-01-20'),
 (4, 'Chen Wei',        'Astana',   DATE '2024-05-11'),
 (5, 'Omar Haddad',     'Shymkent', DATE '2024-09-30'),
 (6, 'Elena Petrova',   'Almaty',   DATE '2025-02-05');

INSERT INTO rentals VALUES
 ( 1, 1, 101, DATE '2024-04-05', DATE '2024-04-08', 13.50),
 ( 2, 1, 103, DATE '2024-06-11', DATE '2024-06-16', 35.00),
 ( 3, 1, 108, DATE '2025-02-02', DATE '2025-02-04', 18.50),
 ( 4, 1, 102, DATE '2025-05-20', DATE '2025-05-27', 31.50),
 ( 5, 2, 101, DATE '2024-05-01', DATE '2024-05-02',  4.50),
 ( 6, 2, 107, DATE '2024-11-15', DATE '2024-11-19', 48.00),
 ( 7, 2, 107, DATE '2025-03-08', DATE '2025-03-14', 72.00),
 ( 8, 3, 104, DATE '2024-02-14', DATE '2024-02-18', 28.00),
 ( 9, 3, 105, DATE '2024-08-03', DATE '2024-08-06', 27.75),
 (10, 3, 104, DATE '2025-01-09', DATE '2025-01-10',  7.00),
 (11, 3, 105, DATE '2025-06-01', DATE '2025-06-09', 74.00),
 (12, 4, 104, DATE '2024-07-19', DATE '2024-07-21', 14.00),
 (13, 4, 105, DATE '2025-04-12', DATE '2025-04-15', 27.75),
 (14, 4, 103, DATE '2025-07-23', DATE '2025-07-29', 42.00),
 (15, 5, 106, DATE '2024-10-05', DATE '2024-10-12', 26.25),
 (16, 5, 106, DATE '2025-01-18', DATE '2025-01-20',  7.50),
 (17, 5, 106, DATE '2025-08-14', DATE '2025-08-21', 26.25),
 (18, 2, 102, DATE '2025-09-02', DATE '2025-09-05', 13.50),
 (19, 1, 101, DATE '2025-10-10', NULL,              NULL),
 (20, 4, 108, DATE '2024-12-28', DATE '2025-01-03', 55.50),
 (21, 3, 103, DATE '2025-02-26', DATE '2025-03-02', 28.00),
 (22, 5, 104, DATE '2025-05-05', DATE '2025-05-08', 21.00);

SELECT
    (SELECT COUNT(*) FROM stations) AS stations,
    (SELECT COUNT(*) FROM bikes)    AS bikes,
    (SELECT COUNT(*) FROM members)  AS members,
    (SELECT COUNT(*) FROM rentals)  AS rentals;


-- ----------------------------------------------------------------------------
-- Part 2: Your First Function
-- ----------------------------------------------------------------------------

-- Exercise 2.1: A function over one row
CREATE OR REPLACE FUNCTION rental_days(p_rental_id INT)
RETURNS INT AS $$
DECLARE
    v_days INT;
BEGIN
    SELECT end_date - start_date
    INTO v_days
    FROM rentals
    WHERE rental_id = p_rental_id;

    RETURN v_days;
END;
$$ LANGUAGE plpgsql;

SELECT rental_days(2);
SELECT rental_days(11);
SELECT rental_days(19);
SELECT rental_days(999);
-- Question: What does your function return for rental 19, and what does it return for rental 999?
-- Are the two NULLS produced for the same reason?
-- Answer: Both return NULL, but for different reasons: for rental 19, end_date is NULL (open rental), so end_date - start_date evaluates to NULL; for rental 999, no row matches WHERE rental_id = 999, so SELECT INTO leaves v_days as NULL.

-- Exercise 2.2: A function over many rows
CREATE OR REPLACE FUNCTION member_rental_count(p_member_id INT)
RETURNS INT AS $$
DECLARE
    v_cnt INT;
BEGIN
    SELECT COUNT(*)
    INTO v_cnt
    FROM rentals
    WHERE member_id = p_member_id;

    RETURN v_cnt;
END;
$$ LANGUAGE plpgsql;

SELECT member_rental_count(1);
SELECT member_rental_count(5);
SELECT member_rental_count(6);
SELECT member_rental_count(99);
-- Question: Member 6 and member 99 both give the same answer. Explain why COUNT(*) returns 0 rather than NULL for a member who does not exist.
-- Answer: COUNT(*) is an aggregate function without a GROUP BY clause, so it always aggregates over the set of matching rows (0 rows) and returns 0 rather than NULL or an empty set.

-- Exercise 2.3: Returning text
CREATE OR REPLACE FUNCTION station_city(p_station_id INT)
RETURNS VARCHAR AS $$
DECLARE
    v_city VARCHAR(40);
BEGIN
    SELECT city
    INTO v_city
    FROM stations
    WHERE station_id = p_station_id;

    RETURN v_city;
END;
$$ LANGUAGE plpgsql;

SELECT station_city(30);
SELECT station_city(77);

-- Exercise 2.4: Using a function inside a query
SELECT
    rental_id,
    member_id,
    rental_days(rental_id) AS days
FROM rentals
WHERE rental_days(rental_id) > 4
ORDER BY days DESC, rental_id;


-- ----------------------------------------------------------------------------
-- Part 3: Parameter Modes
-- ----------------------------------------------------------------------------

-- Exercise 3.1: IN parameters
CREATE OR REPLACE FUNCTION fee_with_discount(p_fee NUMERIC, p_percent NUMERIC)
RETURNS NUMERIC AS $$
BEGIN
    RETURN ROUND(p_fee * (1 - p_percent / 100.0), 2);
END;
$$ LANGUAGE plpgsql;

SELECT fee_with_discount(74.00, 15);

-- Exercise 3.2: OUT parameters
CREATE OR REPLACE FUNCTION member_stats(
    p_member_id INT,
    OUT rental_cnt INT,
    OUT total_fee NUMERIC,
    OUT last_start DATE
)
AS $$
BEGIN
    SELECT
        COUNT(*),
        COALESCE(SUM(fee), 0),
        MAX(start_date)
    INTO
        rental_cnt,
        total_fee,
        last_start
    FROM rentals
    WHERE member_id = p_member_id;
END;
$$ LANGUAGE plpgsql;

SELECT member_stats(3);
SELECT * FROM member_stats(3);
SELECT * FROM member_stats(6);
-- Question: How does the output of the two calls differ? Which form would you use inside a larger query, and why? What do you get for member 6?
-- Answer: SELECT member_stats(3) returns a single composite record column; SELECT * FROM member_stats(3) expands the OUT parameters into separate columns (rental_cnt, total_fee, last_start). Use SELECT * FROM ... (or LATERAL) in larger queries to reference individual columns cleanly. For member 6, it returns (0, 0, NULL).

-- Exercise 3.3: INOUT parameters
CREATE OR REPLACE FUNCTION apply_late_fee(INOUT p_fee NUMERIC)
AS $$
BEGIN
    p_fee := COALESCE(p_fee, 0) + 5.00;
END;
$$ LANGUAGE plpgsql;

SELECT apply_late_fee(fee) FROM rentals WHERE rental_id = 1;
-- Question: The function has no RETURNS clause and no RETURN statement. Why does it still produce a value?
-- Answer: An INOUT parameter acts as both input and output; PostgreSQL implicitly treats INOUT parameters as return columns and returns their final values at the end of the function body.

-- Exercise 3.4: VARIADIC parameters
CREATE OR REPLACE FUNCTION fee_summary(
    VARIADIC p_fees NUMERIC[],
    OUT total NUMERIC,
    OUT average NUMERIC,
    OUT largest NUMERIC
)
AS $$
BEGIN
    SELECT
        COALESCE(SUM(p_fees[g.i]), 0),
        ROUND(AVG(p_fees[g.i]), 2),
        MAX(p_fees[g.i])
    INTO
        total,
        average,
        largest
    FROM generate_subscripts(p_fees, 1) AS g(i);
END;
$$ LANGUAGE plpgsql;

SELECT * FROM fee_summary(13.50, 35.00, 18.50, 31.50);
-- Question: What happens if you call fee_summary() with no arguments at all? Why must a VARIADIC parameter be the last one in the list?
-- Answer: Calling fee_summary() with no arguments fails because no matching function signature exists for 0 arguments. VARIADIC must be last so positional/named arguments after it cannot create ambiguous boundaries between fixed parameters and variadic list items.

-- Exercise 3.5: Choosing a mode
-- (a) Row ID to look up -> IN (default): only an input identifier is needed and should not be modified.
-- (b) Running balance passed in and updated -> INOUT: the caller supplies the starting balance and receives the updated balance back.
-- (c) List of station IDs of unknown length -> VARIADIC: lets callers pass a flexible number of station IDs directly as arguments.
-- (d) Two statistics returned together from one pass -> OUT (two OUT parameters): returns multiple values cleanly without needing a custom composite type.


-- ----------------------------------------------------------------------------
-- Part 4: Default Values and Function Overloading
-- ----------------------------------------------------------------------------

-- Exercise 4.1: A function with one parameter
CREATE OR REPLACE FUNCTION total_fees(p_member_id INT)
RETURNS NUMERIC AS $$
DECLARE
    v_total NUMERIC;
BEGIN
    SELECT COALESCE(SUM(fee), 0)
    INTO v_total
    FROM rentals
    WHERE member_id = p_member_id;

    RETURN v_total;
END;
$$ LANGUAGE plpgsql;

SELECT total_fees(1);
SELECT total_fees(6);

-- Exercise 4.2: Overloading the name
CREATE OR REPLACE FUNCTION total_fees(p_member_id INT, p_from_date DATE)
RETURNS NUMERIC AS $$
DECLARE
    v_total NUMERIC;
BEGIN
    SELECT COALESCE(SUM(fee), 0)
    INTO v_total
    FROM rentals
    WHERE member_id = p_member_id
      AND start_date >= p_from_date;

    RETURN v_total;
END;
$$ LANGUAGE plpgsql;

SELECT total_fees(1, DATE '2024-01-01');
SELECT total_fees(1, DATE '2025-01-01');

-- Exercise 4.3: Giving a parameter a default value
CREATE OR REPLACE FUNCTION total_fees(
    p_member_id INT,
    p_from_date DATE DEFAULT DATE '2025-01-01'
)
RETURNS NUMERIC AS $$
DECLARE
    v_total NUMERIC;
BEGIN
    SELECT COALESCE(SUM(fee), 0)
    INTO v_total
    FROM rentals
    WHERE member_id = p_member_id
      AND start_date >= p_from_date;

    RETURN v_total;
END;
$$ LANGUAGE plpgsql;

-- Calling SELECT total_fees(1); now produces an ambiguity error because both
-- total_fees(integer) and total_fees(integer, date) with default match 1 argument:
-- ERROR:  function total_fees(integer) is not unique
-- HINT:  Could not choose a best candidate function. You might need to add explicit type casts.

-- Exercise 4.4: Resolving the ambiguity
DROP FUNCTION total_fees(INTEGER);
SELECT total_fees(1);
-- Question: Which of the two functions answers the call now, and what value does it return?
-- Would dropping the other version have given the same answer?
-- Answer: The two-parameter version total_fees(integer, date) answers using the default p_from_date = DATE '2025-01-01' (returning 50.00 for member 1). Dropping the two-parameter version instead would have called total_fees(integer), returning all-time fees (98.50 for member 1).

-- Exercise 4.5: Overloading on type, not just on count
CREATE OR REPLACE FUNCTION total_fees(p_member_name VARCHAR)
RETURNS NUMERIC AS $$
DECLARE
    v_total NUMERIC;
BEGIN
    SELECT COALESCE(SUM(r.fee), 0)
    INTO v_total
    FROM members m
    LEFT JOIN rentals r ON r.member_id = m.member_id
    WHERE m.full_name = p_member_name;

    RETURN v_total;
END;
$$ LANGUAGE plpgsql;

SELECT total_fees('Aisha Nurlanova');
SELECT total_fees(1);
-- Question: Why does adding this version not reintroduce the error of Exercise 4.3?
-- Why do the two calls above refer to the same member (Aisha Nurlanova is member 1) but return different numbers?
-- Answer: 'Aisha Nurlanova' resolves to varchar/text, whereas 1 resolves to integer, so there is no signature ambiguity. total_fees('Aisha Nurlanova') sums all fees for Aisha (98.50), while total_fees(1) uses the default date >= '2025-01-01' (50.00).


-- ----------------------------------------------------------------------------
-- Part 5: Functions That Return a Table
-- ----------------------------------------------------------------------------

-- Exercise 5.1: Search by pattern
CREATE OR REPLACE FUNCTION find_bikes(p_pattern VARCHAR)
RETURNS TABLE (
    found_id INT,
    found_model VARCHAR,
    found_rate NUMERIC
) AS $$
BEGIN
    RETURN QUERY
    SELECT
        b.bike_id,
        b.model::VARCHAR,
        b.daily_rate::NUMERIC
    FROM bikes b
    WHERE b.model ILIKE p_pattern
    ORDER BY b.bike_id;
END;
$$ LANGUAGE plpgsql;

SELECT * FROM find_bikes('%road%');
SELECT * FROM find_bikes('%Mini');
SELECT find_bikes('%road%');
-- Question: Now run SELECT find_bikes('%road%'); without the FROM. How does the shape of the result change, and why?
-- Answer: Without FROM, PostgreSQL invokes the function in the SELECT list and returns a single column of anonymous record tuples (e.g., (105,"Road Sprint",9.25), (108,"Road Sprint",9.25)) instead of separate named columns in a table relation.

-- Exercise 5.2: A table from a join
CREATE OR REPLACE FUNCTION member_history(p_member_id INT)
RETURNS TABLE (
    rental_id INT,
    bike_model VARCHAR,
    station_name VARCHAR,
    duration_days INT,
    fee NUMERIC
) AS $$
BEGIN
    RETURN QUERY
    SELECT
        r.rental_id,
        b.model::VARCHAR,
        s.station_name::VARCHAR,
        (r.end_date - r.start_date)::INT,
        r.fee::NUMERIC
    FROM rentals r
    JOIN bikes b ON b.bike_id = r.bike_id
    LEFT JOIN stations s ON s.station_id = b.station_id
    WHERE r.member_id = p_member_id
    ORDER BY r.start_date, r.rental_id;
END;
$$ LANGUAGE plpgsql;

SELECT * FROM member_history(3);

-- Exercise 5.3: When the column names collide
-- Unqualified bike_id / model inside the function collide with RETURNS TABLE output variable names:
-- ERROR:  column reference "bike_id" is ambiguous
-- DETAIL:  It could refer to either a PL/pgSQL variable or a table column.

-- Fix 1: Rename output columns
CREATE OR REPLACE FUNCTION bike_list_renamed(p_station_id INT)
RETURNS TABLE (out_bike_id INT, out_model VARCHAR) AS $$
BEGIN
    RETURN QUERY
    SELECT bike_id, model::VARCHAR
    FROM bikes
    WHERE station_id = p_station_id;
END;
$$ LANGUAGE plpgsql;

-- Fix 2: Keep output column names and qualify table columns with an alias
CREATE OR REPLACE FUNCTION bike_list(p_station_id INT)
RETURNS TABLE (bike_id INT, model VARCHAR) AS $$
BEGIN
    RETURN QUERY
    SELECT b.bike_id, b.model::VARCHAR
    FROM bikes AS b
    WHERE b.station_id = p_station_id;
END;
$$ LANGUAGE plpgsql;

SELECT * FROM bike_list(10);

-- Exercise 5.4: Casting the output
CREATE OR REPLACE FUNCTION station_board(p_city VARCHAR)
RETURNS TABLE (
    s_name VARCHAR,
    s_bikes INT,
    s_free INT
) AS $$
BEGIN
    RETURN QUERY
    SELECT
        s.station_name::VARCHAR,
        COUNT(b.bike_id)::INT AS parked_cnt,
        (s.capacity - COUNT(b.bike_id))::INT AS free_docks
    FROM stations s
    LEFT JOIN bikes b ON b.station_id = s.station_id
    WHERE s.city = p_city
    GROUP BY s.station_id, s.station_name, s.capacity
    ORDER BY s.station_id;
END;
$$ LANGUAGE plpgsql;

SELECT * FROM station_board('Almaty');
-- Question: The aggregate COUNT(*) produces a BIGINT. What happens if you declare the column as INT and do not cast it? Show the message you get.
-- Answer: PostgreSQL rejects the function or query with a type mismatch error:
-- ERROR:  structure of query does not match function result type
-- DETAIL:  Returned type bigint does not match expected type integer in column 2.


-- ----------------------------------------------------------------------------
-- Part 6: Block Structure, DO Blocks and Subblocks
-- ----------------------------------------------------------------------------

-- Exercise 6.1: An anonymous block
DO $$
<<rental_report>>
DECLARE
    total_rentals INTEGER := 0;
BEGIN
    SELECT COUNT(*) INTO total_rentals FROM rentals;
    RAISE NOTICE 'The rentals table holds % rows', total_rentals;
END rental_report $$;
-- Question: What happens if the label after END does not match the one at the top?
-- Answer: PostgreSQL raises a syntax error because the closing label after END must match the block's opening label.

-- Exercise 6.2: A subblock and a hidden variable
DO $$
<<outer_block>>
DECLARE
    fee_total NUMERIC;
BEGIN
    SELECT COALESCE(SUM(fee), 0) INTO fee_total FROM rentals;
    RAISE NOTICE 'Outer fee_total (before subblock): %', fee_total;

    <<inner_block>>
    DECLARE
        fee_total NUMERIC;
    BEGIN
        SELECT COALESCE(SUM(fee), 0)
        INTO fee_total
        FROM rentals
        WHERE start_date >= DATE '2025-01-01';

        RAISE NOTICE 'Inner fee_total (2025+): %', fee_total;
        RAISE NOTICE 'Outer fee_total (via label): %', outer_block.fee_total;
    END inner_block;

    RAISE NOTICE 'Outer fee_total (after subblock): %', fee_total;
END outer_block $$;
-- Question: Write down the four numbers your block prints. Did the assignment inside the subblock change the outer variable? What does that tell you about the scope of a declaration?
-- Answer: Outer before = 559.75, Inner (2025+) = 320.75, Outer via label = 559.75, Outer after = 559.75. Assigning to inner fee_total did not change outer_block.fee_total because inner declarations shadow outer ones within the subblock's lexical scope.

-- Exercise 6.3: Declarations are local
-- If a second subblock references a variable declared only inside the first subblock, PL/pgSQL fails at compile/parse time because that variable is out of scope outside the first subblock.
DO $$
DECLARE
    shared_note TEXT;
BEGIN
    BEGIN
        shared_note := 'Set in first subblock';
    END;

    BEGIN
        RAISE NOTICE 'Second subblock sees outer variable: %', shared_note;
    END;
END $$;

-- Exercise 6.4: From a block to a function
CREATE OR REPLACE FUNCTION fee_split(
    p_from_date DATE,
    OUT before_total NUMERIC,
    OUT after_total NUMERIC
)
AS $$
BEGIN
    SELECT COALESCE(SUM(fee), 0)
    INTO before_total
    FROM rentals
    WHERE start_date < p_from_date;

    SELECT COALESCE(SUM(fee), 0)
    INTO after_total
    FROM rentals
    WHERE start_date >= p_from_date;
END;
$$ LANGUAGE plpgsql;

SELECT * FROM fee_split(DATE '2025-01-01');
SELECT before_total + after_total AS combined_total, (SELECT SUM(fee) FROM rentals) AS table_total
FROM fee_split(DATE '2025-01-01');


-- ----------------------------------------------------------------------------
-- Part 7: Practical Scenarios
-- ----------------------------------------------------------------------------

-- Exercise 7.1: Station occupancy
CREATE OR REPLACE FUNCTION station_load(
    p_station_id INT,
    OUT bikes_parked INT,
    OUT capacity_pct NUMERIC
)
AS $$
DECLARE
    v_capacity INT;
BEGIN
    SELECT capacity
    INTO v_capacity
    FROM stations
    WHERE station_id = p_station_id;

    SELECT COUNT(*)::INT
    INTO bikes_parked
    FROM bikes
    WHERE station_id = p_station_id;

    IF v_capacity IS NULL OR v_capacity <= 0 THEN
        capacity_pct := 0.0;
    ELSE
        capacity_pct := ROUND((bikes_parked::NUMERIC / v_capacity::NUMERIC) * 100, 1);
    END IF;
END;
$$ LANGUAGE plpgsql;

SELECT s.station_id, s.station_name, l.*
FROM stations s, LATERAL station_load(s.station_id) l
ORDER BY s.station_id;
-- Question: Station 50 has capacity 0; what should it return and why?
-- Answer: Returning 0.0 (or NULL if undefined) avoids division by zero; 0.0 is clean and numeric for reporting when a depot/station has zero dock capacity.

-- Exercise 7.2: Top members, with a default
CREATE OR REPLACE FUNCTION top_members(p_limit INT DEFAULT 3)
RETURNS TABLE (
    member_name VARCHAR,
    rental_count INT,
    total_spent NUMERIC
) AS $$
BEGIN
    RETURN QUERY
    SELECT
        m.full_name::VARCHAR,
        COUNT(r.rental_id)::INT AS rental_count,
        COALESCE(SUM(r.fee), 0)::NUMERIC AS total_spent
    FROM members m
    LEFT JOIN rentals r ON r.member_id = m.member_id
    GROUP BY m.member_id, m.full_name
    ORDER BY total_spent DESC, m.member_id
    LIMIT p_limit;
END;
$$ LANGUAGE plpgsql;

SELECT * FROM top_members();
SELECT * FROM top_members(6);
-- Question: One member has more rentals than the member ranked above them, yet is ranked lower. Which member, and why is that not a bug?
-- Answer: Omar Haddad (member 5) has 4 rentals ($81.00) while Daniyar Serik (member 2) has 4 rentals ($138.00), or Marta Kowalski (member 3) has 5 rentals ($164.75) vs Aisha Nurlanova (member 1) with 4 rentals ($98.50). Because ranking is ordered by total_spent DESC, higher spending ranks above higher rental count—not a bug.

-- Exercise 7.3: An invoice for an open rental
CREATE OR REPLACE FUNCTION rental_invoice(p_rental_id INT)
RETURNS TABLE (
    member_name VARCHAR,
    bike_model VARCHAR,
    days INT,
    amount_owed NUMERIC,
    status VARCHAR
) AS $$
BEGIN
    RETURN QUERY
    SELECT
        m.full_name::VARCHAR,
        b.model::VARCHAR,
        (COALESCE(r.end_date, CURRENT_DATE) - r.start_date)::INT AS days,
        ROUND(((COALESCE(r.end_date, CURRENT_DATE) - r.start_date)::NUMERIC * b.daily_rate), 2)::NUMERIC AS amount_owed,
        CASE WHEN r.end_date IS NULL THEN 'OPEN' ELSE 'CLOSED' END::VARCHAR AS status
    FROM rentals r
    JOIN members m ON m.member_id = r.member_id
    JOIN bikes b ON b.bike_id = r.bike_id
    WHERE r.rental_id = p_rental_id;
END;
$$ LANGUAGE plpgsql;

SELECT * FROM rental_invoice(11);
SELECT * FROM rental_invoice(19);
-- Question: Does rental 11 match stored fee? Why does rental 19 change daily, and can a function using CURRENT_DATE be IMMUTABLE?
-- Answer: Rental 11 has 8 days * 9.25 = 74.00, matching stored fee 74.00. Rental 19 has end_date IS NULL, so days = CURRENT_DATE - start_date grows each day. It cannot be IMMUTABLE because CURRENT_DATE depends on the current transaction/statement clock (it is VOLATILE/STABLE, not pure/immutable).

-- Exercise 7.4: A report per city
CREATE OR REPLACE FUNCTION city_report(p_city VARCHAR)
RETURNS TABLE (
    member_count INT,
    rental_count INT,
    total_revenue NUMERIC
) AS $$
BEGIN
    RETURN QUERY
    SELECT
        COUNT(DISTINCT m.member_id)::INT,
        COUNT(r.rental_id)::INT,
        COALESCE(SUM(r.fee), 0)::NUMERIC
    FROM members m
    LEFT JOIN rentals r ON r.member_id = m.member_id
    WHERE m.city = p_city;
END;
$$ LANGUAGE plpgsql;

CREATE OR REPLACE FUNCTION city_report(p_city VARCHAR, p_from_date DATE)
RETURNS TABLE (
    member_count INT,
    rental_count INT,
    total_revenue NUMERIC
) AS $$
BEGIN
    RETURN QUERY
    SELECT
        COUNT(DISTINCT m.member_id)::INT,
        COUNT(r.rental_id)::INT,
        COALESCE(SUM(r.fee), 0)::NUMERIC
    FROM members m
    LEFT JOIN rentals r
        ON r.member_id = m.member_id
       AND r.start_date >= p_from_date
    WHERE m.city = p_city;
END;
$$ LANGUAGE plpgsql;

SELECT * FROM city_report('Almaty');
SELECT * FROM city_report('Almaty', DATE '2025-01-01');
-- Question: Does the date condition belong in ON or WHERE in the two-parameter version?
-- Answer: In the ON clause of the LEFT JOIN so members in Almaty with no rentals on/after p_from_date (such as Elena Petrova, member 6) are still counted as members with 0 qualifying rentals. Putting r.start_date >= p_from_date in WHERE would turn the LEFT JOIN into an INNER JOIN and drop members without matching rentals.


-- ----------------------------------------------------------------------------
-- Lab Questions & Answers
-- ----------------------------------------------------------------------------
/*
1. Name vs. signature & dropping overloaded functions:
   The name is just the identifier, while the signature includes the function name plus its parameter types. PostgreSQL requires the argument types in DROP FUNCTION when multiple functions share the same name so it knows which overload to remove.

2. Purpose of dollar quoting ($$):
   It avoids escaping single quotes inside SQL/PL/pgSQL bodies. Example body:
   BEGIN RETURN 'Aisha''s bike'; END; (with $$, no doubled quotes are needed inside strings).

3. OUT parameters vs. RETURNS TABLE:
   Use OUT parameters for a single row of multiple return values (scalar/record summary), and RETURNS TABLE when returning a set/table of zero, one, or many rows.

4. Why VARIADIC must be last:
   If followed by another parameter, calls like fn(1, 2, 3) could not unambiguously separate variadic items from trailing parameters.

5. RETURN vs. RETURN QUERY:
   RETURN returns a single scalar/composite value (or exits a function), whereas RETURN QUERY executes a SELECT query and appends all returned rows to the result set of a set/table-returning function.

6. DEFAULT parameter breaking an existing call:
   Adding a default to an existing function or creating another overload with defaults can make a call match multiple candidates (ambiguous function error). Avoid this by carefully planning signatures/defaults and testing calls before deploying.

7. Subblock variable lifetime & shadowing:
   Variables declared in a subblock go out of scope when the subblock ends. A shadowed outer variable can be accessed using the outer block's label: <<outer>> ... outer.var_name.

8. Advantage & disadvantage of business logic in stored functions:
   Advantage: centralized enforcement and fewer network round trips. Disadvantage: tighter coupling to PostgreSQL and harder application-level unit testing/versioning.

9. Trusted (PL/pgSQL) vs. untrusted (PL/Python) languages:
   Trusted languages are sandboxed inside the database and can be used by non-superusers; untrusted languages can access the OS/filesystem/network and require superuser privileges.

10. CREATE OR REPLACE with changed argument types:
    Changing argument types creates a new overloaded function signature rather than replacing the old one, leaving both versions in the database and risking accidental calls to the old signature.
*/


-- ----------------------------------------------------------------------------
-- Additional Challenges (Optional)
-- ----------------------------------------------------------------------------

-- Challenge 1: busiest_station
CREATE OR REPLACE FUNCTION busiest_station(p_from_date DATE DEFAULT DATE '2024-01-01')
RETURNS TABLE (
    station_id INT,
    station_name VARCHAR,
    total_rental_days INT
) AS $$
BEGIN
    RETURN QUERY
    SELECT
        s.station_id,
        s.station_name::VARCHAR,
        COALESCE(SUM(COALESCE(r.end_date, CURRENT_DATE) - r.start_date), 0)::INT AS total_rental_days
    FROM stations s
    LEFT JOIN bikes b ON b.station_id = s.station_id
    LEFT JOIN rentals r
        ON r.bike_id = b.bike_id
       AND r.start_date >= p_from_date
    GROUP BY s.station_id, s.station_name
    ORDER BY total_rental_days DESC, s.station_id
    LIMIT 1;
END;
$$ LANGUAGE plpgsql;

-- Challenge 2: Loop over members with FOR rec IN SELECT ... LOOP
CREATE OR REPLACE FUNCTION log_member_activity()
RETURNS VOID AS $$
DECLARE
    rec RECORD;
BEGIN
    FOR rec IN
        SELECT
            m.member_id,
            m.full_name,
            COUNT(r.rental_id) AS cnt,
            COALESCE(SUM(r.fee), 0) AS spent
        FROM members m
        LEFT JOIN rentals r ON r.member_id = m.member_id
        GROUP BY m.member_id, m.full_name
        ORDER BY m.member_id
    LOOP
        RAISE NOTICE 'Member % (%): % rentals, total fee %',
            rec.member_id, rec.full_name, rec.cnt, rec.spent;
    END LOOP;
END;
$$ LANGUAGE plpgsql;
-- Comparison: A single set-based SELECT query is faster, cleaner, and preferred for data retrieval in production; row-by-row loops with RAISE NOTICE are mainly for logging/notices or procedural control flow.

-- Challenge 3: rental_days with RAISE EXCEPTION on unknown rental_id
CREATE OR REPLACE FUNCTION rental_days_strict(p_rental_id INT)
RETURNS INT AS $$
DECLARE
    v_days INT;
    v_exists BOOLEAN;
BEGIN
    SELECT EXISTS(SELECT 1 FROM rentals WHERE rental_id = p_rental_id)
    INTO v_exists;

    IF NOT v_exists THEN
        RAISE EXCEPTION 'Unknown rental_id: %', p_rental_id;
    END IF;

    SELECT end_date - start_date
    INTO v_days
    FROM rentals
    WHERE rental_id = p_rental_id;

    RETURN v_days;
END;
$$ LANGUAGE plpgsql;
-- Decision: Raising an exception helps catch invalid IDs in procedural code, but inside a large query it aborts the entire statement if any row has an unexpected/missing ID, so returning NULL or filtering beforehand is often safer in set queries.

-- Challenge 4: Overloaded fee_report(INT) and fee_report(VARCHAR) vs fee_report(TEXT)
CREATE OR REPLACE FUNCTION fee_report(p_member_id INT)
RETURNS NUMERIC AS $$
BEGIN
    RETURN total_fees(p_member_id);
END;
$$ LANGUAGE plpgsql;

CREATE OR REPLACE FUNCTION fee_report(p_city VARCHAR)
RETURNS NUMERIC AS $$
BEGIN
    RETURN COALESCE((SELECT SUM(fee) FROM rentals r JOIN members m ON m.member_id = r.member_id WHERE m.city = p_city), 0);
END;
$$ LANGUAGE plpgsql;
-- Adding fee_report(TEXT) also succeeds as a distinct signature in PostgreSQL, though string literals like 'Almaty' are initially typed as unknown and resolve to text/varchar depending on candidate resolution.

-- Challenge 5: PROCEDURE to close an open rental
CREATE OR REPLACE PROCEDURE close_rental(
    p_rental_id INT,
    p_end_date DATE DEFAULT CURRENT_DATE
)
LANGUAGE plpgsql
AS $$
DECLARE
    v_start_date DATE;
    v_daily_rate NUMERIC(8,2);
BEGIN
    SELECT r.start_date, b.daily_rate
    INTO v_start_date, v_daily_rate
    FROM rentals r
    JOIN bikes b ON b.bike_id = r.bike_id
    WHERE r.rental_id = p_rental_id AND r.end_date IS NULL;

    IF v_start_date IS NULL THEN
        RAISE EXCEPTION 'Rental % is not open or does not exist', p_rental_id;
    END IF;

    UPDATE rentals
    SET
        end_date = p_end_date,
        fee = ROUND(((p_end_date - v_start_date)::NUMERIC * v_daily_rate), 2)
    WHERE rental_id = p_rental_id;
END;
$$;
-- Procedures are called with CALL and can manage transaction boundaries (COMMIT/ROLLBACK) inside top-level procedure calls, whereas functions are invoked inside SQL expressions and cannot commit/roll back outer transactions directly.
