-- Lab 5: Database Constraints
-- Name: Nurbay Amir
-- Student ID: 25B031436

-- =====================================================
-- Part 1: CHECK constraints
-- =====================================================

-- Task 1.1: Basic CHECK
CREATE TABLE employees (
    employee_id INTEGER,
    first_name  TEXT,
    last_name   TEXT,
    age         INTEGER CHECK (age BETWEEN 18 AND 65),   -- age must be between 18 and 65
    salary      NUMERIC CHECK (salary > 0)               -- salary must be greater than 0
);

-- Task 1.2: Named CHECK
CREATE TABLE products_catalog (
    product_id     INTEGER,
    product_name   TEXT,
    regular_price  NUMERIC,
    discount_price NUMERIC,
    CONSTRAINT valid_discount CHECK (
        regular_price > 0
        AND discount_price > 0
        AND discount_price < regular_price     -- discount must be lower than the regular price
    )
);

-- Task 1.3: Multiple column CHECK
CREATE TABLE bookings (
    booking_id     INTEGER,
    check_in_date  DATE,
    check_out_date DATE,
    num_guests     INTEGER CHECK (num_guests BETWEEN 1 AND 10),
    CHECK (check_out_date > check_in_date)    -- check-out must be after check-in
);

-- Task 1.4: Testing CHECK
-- Valid data
INSERT INTO employees VALUES (1, 'Amir', 'Nurbay', 19, 250000),
                             (2, 'Dana', 'Omarova', 45, 600000);
INSERT INTO products_catalog VALUES (1, 'Laptop', 450000, 399000),
                                    (2, 'Keyboard', 20000, 15000);
INSERT INTO bookings VALUES (1, '2026-11-01', '2026-11-05', 2),
                            (2, '2026-12-20', '2026-12-27', 4);

-- Invalid data
-- INSERT INTO employees VALUES (3, 'Too', 'Young', 16, 300000);
-- ERROR: violates check constraint "employees_age_check" — age 16 is below 18

-- INSERT INTO employees VALUES (4, 'Zero', 'Salary', 30, 0);
-- ERROR: violates check constraint "employees_salary_check" — salary must be > 0

-- INSERT INTO products_catalog VALUES (3, 'Mouse', 5000, 6000);
-- ERROR: violates check constraint "valid_discount" — discount_price is higher than regular_price

-- INSERT INTO products_catalog VALUES (4, 'Cable', 0, 0);
-- ERROR: violates check constraint "valid_discount" — prices must be > 0

-- INSERT INTO bookings VALUES (3, '2026-11-01', '2026-11-05', 12);
-- ERROR: violates check constraint "bookings_num_guests_check" — 12 guests, max is 10

-- INSERT INTO bookings VALUES (4, '2026-11-10', '2026-11-08', 2);
-- ERROR: violates check constraint "bookings_check" — check-out is before check-in

-- =====================================================
-- Part 2: NOT NULL constraints
-- =====================================================

-- Task 2.1
CREATE TABLE customers (
    customer_id       INTEGER NOT NULL,
    email             TEXT    NOT NULL,
    phone             TEXT,                 -- can be NULL
    registration_date DATE    NOT NULL
);

-- Task 2.2: Combining constraints
CREATE TABLE inventory (
    item_id      INTEGER   NOT NULL,
    item_name    TEXT      NOT NULL,
    quantity     INTEGER   NOT NULL CHECK (quantity >= 0),
    unit_price   NUMERIC   NOT NULL CHECK (unit_price > 0),
    last_updated TIMESTAMP NOT NULL
);

-- Task 2.3: Testing NOT NULL
-- 1. Complete records
INSERT INTO customers VALUES (1, 'a@mail.kz', '+77010000001', '2026-10-01');
INSERT INTO inventory VALUES (1, 'Notebook', 50, 450, NOW()),
                             (2, 'Pen', 0, 150, NOW());

-- 3. NULL in a nullable column (phone) — works
INSERT INTO customers VALUES (2, 'b@mail.kz', NULL, '2026-10-02');

-- 2. NULL in NOT NULL columns
-- INSERT INTO customers VALUES (3, NULL, '+77010000003', '2026-10-03');
-- ERROR: null value in column "email" violates not-null constraint

-- INSERT INTO customers VALUES (4, 'd@mail.kz', NULL, NULL);
-- ERROR: null value in column "registration_date" violates not-null constraint

-- INSERT INTO inventory VALUES (3, NULL, 5, 100, NOW());
-- ERROR: null value in column "item_name" violates not-null constraint

-- INSERT INTO inventory VALUES (4, 'Stapler', -1, 900, NOW());
-- ERROR: violates check constraint "inventory_quantity_check" — quantity cannot be negative

-- =====================================================
-- Part 3: UNIQUE constraints
-- =====================================================

-- Task 3.1: Single column UNIQUE
CREATE TABLE users (
    user_id    INTEGER,
    username   TEXT UNIQUE,
    email      TEXT UNIQUE,
    created_at TIMESTAMP
);

-- Task 3.2: Multi-column UNIQUE
CREATE TABLE course_enrollments (
    enrollment_id INTEGER,
    student_id    INTEGER,
    course_code   TEXT,
    semester      TEXT,
    UNIQUE (student_id, course_code, semester)   -- the combination of three columns must be unique
);
INSERT INTO course_enrollments VALUES (1, 1, 'CSE1301', 'Fall 2026'),
                                      (2, 1, 'CSE1301', 'Spring 2027'),  -- same course, other semester — OK
                                      (3, 2, 'CSE1301', 'Fall 2026');    -- other student — OK

-- INSERT INTO course_enrollments VALUES (4, 1, 'CSE1301', 'Fall 2026');
-- ERROR: duplicate key value violates unique constraint
-- "course_enrollments_student_id_course_code_semester_key" — same student, course and semester

-- Task 3.3: Named UNIQUE constraints
-- In 3.1 PostgreSQL gave the constraints automatic names; replace them with our own
ALTER TABLE users DROP CONSTRAINT users_username_key;
ALTER TABLE users DROP CONSTRAINT users_email_key;
ALTER TABLE users ADD CONSTRAINT unique_username UNIQUE (username);
ALTER TABLE users ADD CONSTRAINT unique_email UNIQUE (email);

INSERT INTO users VALUES (1, 'amir', 'amir@kbtu.kz', NOW()),
                         (2, 'dana', 'dana@kbtu.kz', NOW());

-- INSERT INTO users VALUES (3, 'amir', 'other@mail.kz', NOW());
-- ERROR: duplicate key value violates unique constraint "unique_username" — username 'amir' already exists

-- INSERT INTO users VALUES (4, 'newuser', 'amir@kbtu.kz', NOW());
-- ERROR: duplicate key value violates unique constraint "unique_email" — email already exists

-- =====================================================
-- Part 4: PRIMARY KEY constraints
-- =====================================================

-- Task 4.1: Single column PK
CREATE TABLE departments (
    dept_id   INTEGER PRIMARY KEY,
    dept_name TEXT NOT NULL,
    location  TEXT
);
INSERT INTO departments VALUES (1, 'IT', 'Almaty'),
                               (2, 'Sales', 'Astana'),
                               (3, 'HR', 'Almaty');

-- INSERT INTO departments VALUES (1, 'Duplicate', 'Almaty');
-- ERROR: duplicate key value violates unique constraint "departments_pkey" — dept_id 1 already exists

-- INSERT INTO departments VALUES (NULL, 'No id', 'Almaty');
-- ERROR: null value in column "dept_id" violates not-null constraint — PK cannot be NULL

-- Task 4.2: Composite PK
CREATE TABLE student_courses (
    student_id      INTEGER,
    course_id       INTEGER,
    enrollment_date DATE,
    grade           TEXT,
    PRIMARY KEY (student_id, course_id)
);
INSERT INTO student_courses VALUES (1, 101, '2026-09-01', 'A'),
                                   (1, 102, '2026-09-01', 'B'),
                                   (2, 101, '2026-09-01', 'A');

-- INSERT INTO student_courses VALUES (1, 101, '2026-09-01', 'B');
-- ERROR: duplicate key value violates unique constraint "student_courses_pkey" — pair (1, 101) already exists

-- Task 4.3: Comparison
-- 1. UNIQUE vs PRIMARY KEY:
--    PRIMARY KEY = UNIQUE + NOT NULL. It is the main identifier of a row.
--    UNIQUE only forbids duplicates; it allows NULL (and several NULLs, since NULL is not equal to NULL).
-- 2. Single-column vs composite PK:
--    Single-column — when one column identifies a row by itself (dept_id, an auto ID).
--    Composite — when a row is identified only by a combination of columns,
--    usually in link tables for many-to-many (student_id + course_id).
-- 3. Only one PK, many UNIQUE:
--    A table has exactly one main way to identify a row — that is the PK, other tables reference it.
--    But there can be several other columns that must not repeat (email, username, isbn) — those are UNIQUE.

-- =====================================================
-- Part 5: FOREIGN KEY constraints
-- =====================================================

-- Task 5.1: Basic FK
CREATE TABLE employees_dept (
    emp_id    INTEGER PRIMARY KEY,
    emp_name  TEXT NOT NULL,
    dept_id   INTEGER REFERENCES departments,   -- references departments(dept_id)
    hire_date DATE
);
INSERT INTO employees_dept VALUES (1, 'Aigerim', 1, '2024-03-01'),
                                  (2, 'Nurlan', 2, '2025-06-15'),
                                  (3, 'Saule', 3, '2023-01-10');

-- INSERT INTO employees_dept VALUES (4, 'Ghost', 99, '2026-01-01');
-- ERROR: violates foreign key constraint "employees_dept_dept_id_fkey"
-- — department 99 does not exist in departments

-- Task 5.2: Library schema
CREATE TABLE authors (
    author_id   INTEGER PRIMARY KEY,
    author_name TEXT NOT NULL,
    country     TEXT
);

CREATE TABLE publishers (
    publisher_id   INTEGER PRIMARY KEY,
    publisher_name TEXT NOT NULL,
    city           TEXT
);

CREATE TABLE books (
    book_id          INTEGER PRIMARY KEY,
    title            TEXT NOT NULL,
    author_id        INTEGER REFERENCES authors,
    publisher_id     INTEGER REFERENCES publishers,
    publication_year INTEGER,
    isbn             TEXT UNIQUE
);

INSERT INTO authors VALUES (1, 'Abai Kunanbayev', 'Kazakhstan'),
                           (2, 'George Orwell', 'United Kingdom'),
                           (3, 'Fyodor Dostoevsky', 'Russia');
INSERT INTO publishers VALUES (1, 'Foliant', 'Astana'),
                              (2, 'Penguin Books', 'London'),
                              (3, 'Eksmo', 'Moscow');
INSERT INTO books VALUES (1, 'Words of Edification', 1, 1, 1918, '978-601-000-001-1'),
                         (2, '1984', 2, 2, 1949, '978-014-118-776-1'),
                         (3, 'Animal Farm', 2, 2, 1945, '978-014-118-704-4'),
                         (4, 'Crime and Punishment', 3, 3, 1866, '978-5-04-089000-1');

-- Task 5.3: ON DELETE options
CREATE TABLE categories (
    category_id   INTEGER PRIMARY KEY,
    category_name TEXT NOT NULL
);

CREATE TABLE products_fk (
    product_id   INTEGER PRIMARY KEY,
    product_name TEXT NOT NULL,
    category_id  INTEGER REFERENCES categories ON DELETE RESTRICT
);

CREATE TABLE orders (
    order_id   INTEGER PRIMARY KEY,
    order_date DATE NOT NULL
);

CREATE TABLE order_items (
    item_id    INTEGER PRIMARY KEY,
    order_id   INTEGER REFERENCES orders ON DELETE CASCADE,
    product_id INTEGER REFERENCES products_fk,
    quantity   INTEGER CHECK (quantity > 0)
);

INSERT INTO categories VALUES (1, 'Electronics'), (2, 'Books');
INSERT INTO products_fk VALUES (1, 'Phone', 1), (2, 'Laptop', 1), (3, 'Novel', 2);
INSERT INTO orders VALUES (1, '2026-10-01'), (2, '2026-10-02');
INSERT INTO order_items VALUES (1, 1, 1, 2), (2, 1, 3, 1), (3, 2, 2, 1);

-- Scenario 1: RESTRICT
-- DELETE FROM categories WHERE category_id = 1;
-- ERROR: violates foreign key constraint "products_fk_category_id_fkey"
-- — category 1 still has products (Phone, Laptop), RESTRICT forbids deleting it

-- Scenario 2: CASCADE
DELETE FROM orders WHERE order_id = 1;
SELECT * FROM order_items;
-- Result: items 1 and 2 (they belonged to order 1) were deleted automatically,
-- only item 3 (order 2) is left

-- =====================================================
-- Part 6: E-commerce database
-- =====================================================
-- Separate schema, because customers and orders are already used in Parts 2 and 5
CREATE SCHEMA ecommerce;

CREATE TABLE ecommerce.customers (
    customer_id       INTEGER PRIMARY KEY,
    name              TEXT NOT NULL,
    email             TEXT NOT NULL UNIQUE,
    phone             TEXT,
    registration_date DATE NOT NULL DEFAULT CURRENT_DATE
);

CREATE TABLE ecommerce.products (
    product_id     INTEGER PRIMARY KEY,
    name           TEXT NOT NULL,
    description    TEXT,
    price          NUMERIC(10,2) NOT NULL CHECK (price >= 0),
    stock_quantity INTEGER NOT NULL CHECK (stock_quantity >= 0)
);

CREATE TABLE ecommerce.orders (
    order_id     INTEGER PRIMARY KEY,
    customer_id  INTEGER NOT NULL REFERENCES ecommerce.customers ON DELETE RESTRICT,
    order_date   DATE NOT NULL DEFAULT CURRENT_DATE,
    total_amount NUMERIC(12,2) NOT NULL CHECK (total_amount >= 0),
    status       TEXT NOT NULL DEFAULT 'pending'
                 CHECK (status IN ('pending', 'processing', 'shipped', 'delivered', 'cancelled'))
);
-- ON DELETE RESTRICT: a customer with orders cannot be deleted (order history is kept)

CREATE TABLE ecommerce.order_details (
    order_detail_id INTEGER PRIMARY KEY,
    order_id        INTEGER NOT NULL REFERENCES ecommerce.orders ON DELETE CASCADE,
    product_id      INTEGER NOT NULL REFERENCES ecommerce.products ON DELETE RESTRICT,
    quantity        INTEGER NOT NULL CHECK (quantity > 0),
    unit_price      NUMERIC(10,2) NOT NULL CHECK (unit_price >= 0)
);
-- ON DELETE CASCADE: when an order is deleted, its lines are deleted too
-- ON DELETE RESTRICT: a product that is already in orders cannot be deleted

INSERT INTO ecommerce.customers VALUES
(1, 'Amir Nurbay',      'amir@mail.kz',    '+77011111111', '2026-09-01'),
(2, 'Aigerim Sadykova', 'aigerim@mail.kz', '+77022222222', '2026-09-05'),
(3, 'Dias Kenzhebek',   'dias@mail.kz',    NULL,           '2026-09-10'),
(4, 'Madina Omarova',   'madina@mail.kz',  '+77044444444', '2026-09-15'),
(5, 'Timur Bekov',      'timur@mail.kz',   '+77055555555', '2026-09-20');

INSERT INTO ecommerce.products VALUES
(1, 'Phone',      'Smartphone 128GB',    250000, 10),
(2, 'Laptop',     '15.6 inch, 16GB RAM', 450000, 5),
(3, 'Headphones', 'Wireless',             35000, 25),
(4, 'Mouse',      'Optical mouse',         8000, 40),
(5, 'Keyboard',   'Mechanical',           25000, 0);

INSERT INTO ecommerce.orders VALUES
(1, 1, '2026-10-01', 285000, 'delivered'),
(2, 2, '2026-10-02', 450000, 'shipped'),
(3, 3, '2026-10-03',  16000, 'processing'),
(4, 1, '2026-10-05',  35000, 'pending'),
(5, 4, '2026-10-06', 250000, 'cancelled');

INSERT INTO ecommerce.order_details VALUES
(1, 1, 1, 1, 250000),
(2, 1, 3, 1,  35000),
(3, 2, 2, 1, 450000),
(4, 3, 4, 2,   8000),
(5, 4, 3, 1,  35000),
(6, 5, 1, 1, 250000);

-- Constraint tests
-- INSERT INTO ecommerce.customers VALUES (6, 'Copy', 'amir@mail.kz', NULL, '2026-10-10');
-- ERROR: violates unique constraint "customers_email_key" — email already exists

-- INSERT INTO ecommerce.products VALUES (6, 'Broken', NULL, -100, 5);
-- ERROR: violates check constraint "products_price_check" — negative price

-- INSERT INTO ecommerce.products VALUES (7, 'Broken', NULL, 100, -5);
-- ERROR: violates check constraint "products_stock_quantity_check" — negative stock

-- INSERT INTO ecommerce.orders VALUES (6, 1, '2026-10-10', 1000, 'lost');
-- ERROR: violates check constraint "orders_status_check" — 'lost' is not an allowed status

-- INSERT INTO ecommerce.orders VALUES (7, 99, '2026-10-10', 1000, 'pending');
-- ERROR: violates foreign key constraint "orders_customer_id_fkey" — customer 99 does not exist

-- INSERT INTO ecommerce.order_details VALUES (7, 1, 1, 0, 250000);
-- ERROR: violates check constraint "order_details_quantity_check" — quantity must be > 0

-- DELETE FROM ecommerce.customers WHERE customer_id = 1;
-- ERROR: violates foreign key constraint "orders_customer_id_fkey" — customer has orders (RESTRICT)

-- DELETE FROM ecommerce.products WHERE product_id = 1;
-- ERROR: violates foreign key constraint "order_details_product_id_fkey" — product is used in orders (RESTRICT)

-- CASCADE test: deleting order 5 also deletes its order_details row
DELETE FROM ecommerce.orders WHERE order_id = 5;
SELECT COUNT(*) FROM ecommerce.order_details;   -- Result: 5 (was 6)