-- ============================================================================
-- Laboratory Work #2: Advanced DDL Operations
-- Topic: Database Creation, Table Management & Data Types
-- File: lab2_advanced_ddl.sql
-- ============================================================================


-- ----------------------------------------------------------------------------
-- Part 1: Multiple Database Management
-- ----------------------------------------------------------------------------

-- Task 1.1: Database Creation with Parameters
-- 1. Create database university_main
CREATE DATABASE university_main
    WITH OWNER = CURRENT_USER
    TEMPLATE = template0
    ENCODING = 'UTF8';

-- 2. Create database university_archive
CREATE DATABASE university_archive
    WITH TEMPLATE = template0
    CONNECTION LIMIT = 50;

-- 3. Create database university_test
CREATE DATABASE university_test
    WITH IS_TEMPLATE = true
    CONNECTION LIMIT = 10;


-- Task 1.2: Tablespace Operations
-- Note: Ensure the directories '/data/students' and '/data/courses' exist on
-- the server and are owned by the postgres OS user before running.
-- 1. Create tablespace student_data
CREATE TABLESPACE student_data
    LOCATION '/data/students';

-- 2. Create tablespace course_data
CREATE TABLESPACE course_data
    OWNER CURRENT_USER
    LOCATION '/data/courses';

-- 3. Create database university_distributed
CREATE DATABASE university_distributed
    WITH TABLESPACE = student_data
    ENCODING = 'LATIN9';


-- ----------------------------------------------------------------------------
-- Part 2: Complex Table Creation
-- (Switch connection to university_main before running Part 2 - Part 5.1)
-- ----------------------------------------------------------------------------
\c university_main

-- Task 2.1: University Management System
-- Table: students
CREATE TABLE students (
    student_id      SERIAL PRIMARY KEY,
    first_name      VARCHAR(50),
    last_name       VARCHAR(50),
    email           VARCHAR(100),
    phone           CHAR(15),
    date_of_birth   DATE,
    enrollment_date DATE,
    gpa             NUMERIC(3, 2),
    is_active       BOOLEAN,
    graduation_year SMALLINT
);

-- Table: professors
CREATE TABLE professors (
    professor_id     SERIAL PRIMARY KEY,
    first_name       VARCHAR(50),
    last_name        VARCHAR(50),
    email            VARCHAR(100),
    office_number    VARCHAR(20),
    hire_date        DATE,
    salary           NUMERIC(12, 2),
    is_tenured       BOOLEAN,
    years_experience INTEGER
);

-- Table: courses
CREATE TABLE courses (
    course_id      SERIAL PRIMARY KEY,
    course_code    CHAR(8),
    course_title   VARCHAR(100),
    description    TEXT,
    credits        SMALLINT,
    max_enrollment INTEGER,
    course_fee     NUMERIC(10, 2),
    is_online      BOOLEAN,
    created_at     TIMESTAMP WITHOUT TIME ZONE
);


-- Task 2.2: Time-based and Specialized Tables
-- Table: class_schedule
CREATE TABLE class_schedule (
    schedule_id  SERIAL PRIMARY KEY,
    course_id    INTEGER,
    professor_id INTEGER,
    classroom    VARCHAR(20),
    class_date   DATE,
    start_time   TIME WITHOUT TIME ZONE,
    end_time     TIME WITHOUT TIME ZONE,
    duration     INTERVAL
);

-- Table: student_records
CREATE TABLE student_records (
    record_id             SERIAL PRIMARY KEY,
    student_id            INTEGER,
    course_id             INTEGER,
    semester              VARCHAR(20),
    year                  INTEGER,
    grade                 CHAR(2),
    attendance_percentage NUMERIC(4, 1),
    submission_timestamp  TIMESTAMP WITH TIME ZONE,
    last_updated          TIMESTAMP WITH TIME ZONE
);


-- ----------------------------------------------------------------------------
-- Part 3: Advanced ALTER TABLE Operations
-- ----------------------------------------------------------------------------

-- Task 3.1: Modifying Existing Tables
-- Modify students table:
ALTER TABLE students
    ADD COLUMN middle_name VARCHAR(30),
    ADD COLUMN student_status VARCHAR(20),
    ALTER COLUMN phone TYPE VARCHAR(20),
    ALTER COLUMN student_status SET DEFAULT 'ACTIVE',
    ALTER COLUMN gpa SET DEFAULT 0.00;

-- Modify professors table:
ALTER TABLE professors
    ADD COLUMN department_code CHAR(5),
    ADD COLUMN research_area TEXT,
    ALTER COLUMN years_experience TYPE SMALLINT,
    ALTER COLUMN is_tenured SET DEFAULT FALSE,
    ADD COLUMN last_promotion_date DATE;

-- Modify courses table:
ALTER TABLE courses
    ADD COLUMN prerequisite_course_id INTEGER,
    ADD COLUMN difficulty_level SMALLINT,
    ALTER COLUMN course_code TYPE VARCHAR(10),
    ALTER COLUMN credits SET DEFAULT 3,
    ADD COLUMN lab_required BOOLEAN DEFAULT FALSE;


-- Task 3.2: Column Management Operations
-- Modify class_schedule table:
ALTER TABLE class_schedule
    ADD COLUMN room_capacity INTEGER,
    DROP COLUMN duration,
    ADD COLUMN session_type VARCHAR(15),
    ALTER COLUMN classroom TYPE VARCHAR(30),
    ADD COLUMN equipment_needed TEXT;

-- Modify student_records table:
ALTER TABLE student_records
    ADD COLUMN extra_credit_points NUMERIC(4, 1),
    ALTER COLUMN grade TYPE VARCHAR(5),
    ALTER COLUMN extra_credit_points SET DEFAULT 0.0,
    ADD COLUMN final_exam_date DATE,
    DROP COLUMN last_updated;


-- ----------------------------------------------------------------------------
-- Part 4: Table Relationships and Management
-- ----------------------------------------------------------------------------

-- Task 4.1: Additional Supporting Tables
-- Table: departments
CREATE TABLE departments (
    department_id    SERIAL PRIMARY KEY,
    department_name  VARCHAR(100),
    department_code  CHAR(5),
    building         VARCHAR(50),
    phone            VARCHAR(15),
    budget           NUMERIC(14, 2),
    established_year INTEGER
);

-- Table: library_books
CREATE TABLE library_books (
    book_id               SERIAL PRIMARY KEY,
    isbn                  CHAR(13),
    title                 VARCHAR(200),
    author                VARCHAR(100),
    publisher             VARCHAR(100),
    publication_date      DATE,
    price                 NUMERIC(10, 2),
    is_available          BOOLEAN,
    acquisition_timestamp TIMESTAMP WITHOUT TIME ZONE
);

-- Table: student_book_loans
CREATE TABLE student_book_loans (
    loan_id     SERIAL PRIMARY KEY,
    student_id  INTEGER,
    book_id     INTEGER,
    loan_date   DATE,
    due_date    DATE,
    return_date DATE,
    fine_amount NUMERIC(10, 2),
    loan_status VARCHAR(20)
);


-- Task 4.2: Table Modifications for Integration
-- 1. Add foreign key columns (without constraints yet)
ALTER TABLE professors
    ADD COLUMN department_id INTEGER;

ALTER TABLE students
    ADD COLUMN advisor_id INTEGER;

ALTER TABLE courses
    ADD COLUMN department_id INTEGER;

-- 2. Create lookup tables
-- Table: grade_scale
CREATE TABLE grade_scale (
    grade_id       SERIAL PRIMARY KEY,
    letter_grade   CHAR(2),
    min_percentage NUMERIC(4, 1),
    max_percentage NUMERIC(4, 1),
    gpa_points     NUMERIC(3, 2)
);

-- Table: semester_calendar
CREATE TABLE semester_calendar (
    semester_id           SERIAL PRIMARY KEY,
    semester_name         VARCHAR(20),
    academic_year         INTEGER,
    start_date            DATE,
    end_date              DATE,
    registration_deadline TIMESTAMP WITH TIME ZONE,
    is_current            BOOLEAN
);


-- ----------------------------------------------------------------------------
-- Part 5: Table Deletion and Cleanup
-- ----------------------------------------------------------------------------

-- Task 5.1: Conditional Table Operations
-- 1. Drop tables if they exist
DROP TABLE IF EXISTS student_book_loans;
DROP TABLE IF EXISTS library_books;
DROP TABLE IF EXISTS grade_scale;

-- 2. Recreate grade_scale with additional description column
CREATE TABLE grade_scale (
    grade_id       SERIAL PRIMARY KEY,
    letter_grade   CHAR(2),
    min_percentage NUMERIC(4, 1),
    max_percentage NUMERIC(4, 1),
    gpa_points     NUMERIC(3, 2),
    description    TEXT
);

-- 3. Drop and recreate semester_calendar with CASCADE
DROP TABLE IF EXISTS semester_calendar CASCADE;

CREATE TABLE semester_calendar (
    semester_id           SERIAL PRIMARY KEY,
    semester_name         VARCHAR(20),
    academic_year         INTEGER,
    start_date            DATE,
    end_date              DATE,
    registration_deadline TIMESTAMP WITH TIME ZONE,
    is_current            BOOLEAN
);


-- Task 5.2: Database Cleanup
-- (Switch away from university_main to postgres before cloning it)
\c postgres

-- 1. Drop university_test and university_distributed if they exist
-- Note: university_test was marked as a template in Task 1.1; reset is_template
-- first so PostgreSQL permits dropping it.
ALTER DATABASE university_test WITH IS_TEMPLATE = false;
DROP DATABASE IF EXISTS university_test;
DROP DATABASE IF EXISTS university_distributed;

-- 2. Create university_backup using university_main as template
CREATE DATABASE university_backup
    WITH TEMPLATE = university_main;
