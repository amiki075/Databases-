-- ============================================================================
-- Laboratory Work 7: Intermediate SQL - Views, Transactions, Constraints,
--                      Data Types, Schemas, Indexes & Authorization
-- Course: CSE1301 Databases (PostgreSQL)
-- ============================================================================
-- Note: In the syllabus (Week #9 - Week #12), Intermediate SQL covers:
--   Join Expressions, Views, Transactions, Integrity Constraints,
--   SQL Data Types and Schemas, Index Definition in SQL, Authorization.
-- Because the Lab 7 PDF document was not attached in this session, this file
-- provides a complete, self-contained PostgreSQL script covering every
-- Intermediate SQL topic required by the syllabus with ready-to-run DDL,
-- DML, views, transactions (including SAVEPOINT / isolation), constraints,
-- custom types/schemas, indexes, and roles/privileges.
-- ============================================================================


-- ----------------------------------------------------------------------------
-- Part 1: Schemas & Custom Data Types (SQL Data Types and Schemas)
-- ----------------------------------------------------------------------------

DROP SCHEMA IF EXISTS lab7_shop CASCADE;
CREATE SCHEMA lab7_shop;
SET search_path TO lab7_shop, public;

CREATE TYPE order_status_enum AS ENUM (
    'pending',
    'paid',
    'shipped',
    'cancelled'
);

CREATE DOMAIN positive_amount AS NUMERIC(12, 2)
    CHECK (VALUE >= 0);


-- ----------------------------------------------------------------------------
-- Part 2: Tables & Integrity Constraints
-- (PRIMARY KEY, FOREIGN KEY, UNIQUE, CHECK, NOT NULL, DEFAULT)
-- ----------------------------------------------------------------------------

CREATE TABLE customers (
    customer_id SERIAL PRIMARY KEY,
    full_name VARCHAR(100) NOT NULL,
    email VARCHAR(120) NOT NULL UNIQUE,
    credit_limit positive_amount NOT NULL DEFAULT 1000.00,
    created_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

CREATE TABLE products (
    product_id SERIAL PRIMARY KEY,
    sku VARCHAR(32) NOT NULL UNIQUE,
    product_name VARCHAR(120) NOT NULL,
    price positive_amount NOT NULL,
    stock_qty INT NOT NULL DEFAULT 0 CHECK (stock_qty >= 0),
    is_active BOOLEAN NOT NULL DEFAULT TRUE
);

CREATE TABLE orders (
    order_id SERIAL PRIMARY KEY,
    customer_id INT NOT NULL,
    status order_status_enum NOT NULL DEFAULT 'pending',
    total_amount positive_amount NOT NULL DEFAULT 0.00,
    ordered_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
    CONSTRAINT fk_orders_customer
        FOREIGN KEY (customer_id)
        REFERENCES customers (customer_id)
        ON UPDATE CASCADE
        ON DELETE RESTRICT
);

CREATE TABLE order_items (
    order_id INT NOT NULL,
    product_id INT NOT NULL,
    quantity INT NOT NULL CHECK (quantity > 0),
    unit_price positive_amount NOT NULL,
    PRIMARY KEY (order_id, product_id),
    CONSTRAINT fk_items_order
        FOREIGN KEY (order_id)
        REFERENCES orders (order_id)
        ON DELETE CASCADE,
    CONSTRAINT fk_items_product
        FOREIGN KEY (product_id)
        REFERENCES products (product_id)
        ON DELETE RESTRICT
);

INSERT INTO customers (full_name, email, credit_limit) VALUES
('Alina Serikova', 'alina@example.com', 2500.00),
('Daniyar Kassymov', 'daniyar@example.com', 1500.00),
('Madina Tulegenova', 'madina@example.com', 5000.00);

INSERT INTO products (sku, product_name, price, stock_qty, is_active) VALUES
('PG-BOOK-07', 'PostgreSQL Internals Guide', 45.00, 30, TRUE),
('SQL-KEYB-01', 'Mechanical Keyboard TKL', 120.00, 15, TRUE),
('USB-HUB-04', 'USB-C Multiport Hub', 35.00, 50, TRUE),
('OLD-CBL-99', 'Legacy VGA Cable', 10.00, 0, FALSE);

INSERT INTO orders (customer_id, status, total_amount) VALUES
(1, 'paid', 165.00),
(2, 'pending', 120.00);

INSERT INTO order_items (order_id, product_id, quantity, unit_price) VALUES
(1, 1, 1, 45.00),
(1, 2, 1, 120.00),
(2, 2, 1, 120.00);


-- ----------------------------------------------------------------------------
-- Part 3: Views & Updatable Views
-- ----------------------------------------------------------------------------

CREATE OR REPLACE VIEW v_active_products AS
SELECT
    product_id,
    sku,
    product_name,
    price,
    stock_qty
FROM products
WHERE is_active = TRUE;

CREATE OR REPLACE VIEW v_customer_order_summary AS
SELECT
    c.customer_id,
    c.full_name,
    c.email,
    COUNT(o.order_id) AS orders_count,
    COALESCE(SUM(o.total_amount), 0.00) AS total_spent,
    c.credit_limit
FROM customers c
LEFT JOIN orders o ON c.customer_id = o.customer_id
GROUP BY c.customer_id, c.full_name, c.email, c.credit_limit;

CREATE OR REPLACE VIEW v_high_value_active_products AS
SELECT
    product_id,
    sku,
    product_name,
    price,
    stock_qty,
    is_active
FROM products
WHERE price >= 50.00 AND is_active = TRUE
WITH LOCAL CHECK OPTION;

SELECT * FROM v_active_products ORDER BY product_id;
SELECT * FROM v_customer_order_summary ORDER BY customer_id;


-- ----------------------------------------------------------------------------
-- Part 4: Index Definition in SQL (B-Tree, Composite, Partial, Expression)
-- ----------------------------------------------------------------------------

-- Standard B-Tree index on foreign key / lookup column
CREATE INDEX idx_orders_customer_id ON orders (customer_id);

-- Composite index for filtering by status and sorting by date
CREATE INDEX idx_orders_status_ordered_at ON orders (status, ordered_at DESC);

-- Partial index for active products only (smaller and faster)
CREATE INDEX idx_products_active_price ON products (price) WHERE is_active = TRUE;

-- Case-insensitive lookup index on customer email
CREATE INDEX idx_customers_lower_email ON customers (LOWER(email));

-- Check query plan usage
EXPLAIN SELECT * FROM orders WHERE customer_id = 1;


-- ----------------------------------------------------------------------------
-- Part 5: Transactions, SAVEPOINT & Isolation Levels
-- ----------------------------------------------------------------------------

-- Example A: Atomic order creation with SAVEPOINT and partial rollback
BEGIN;
SET TRANSACTION ISOLATION LEVEL READ COMMITTED;

INSERT INTO orders (customer_id, status, total_amount)
VALUES (1, 'pending', 45.00);

SAVEPOINT sp_after_order;

-- Suppose an item check fails and we roll back only to the savepoint
UPDATE products
SET stock_qty = stock_qty - 1
WHERE product_id = 1 AND stock_qty >= 1;

ROLLBACK TO SAVEPOINT sp_after_order;
RELEASE SAVEPOINT sp_after_order;

COMMIT;

-- Example B: Serializable transaction template (run as a standalone block)
/*
BEGIN;
SET TRANSACTION ISOLATION LEVEL SERIALIZABLE;
SELECT SUM(total_amount) FROM orders WHERE customer_id = 1;
COMMIT;
*/


-- ----------------------------------------------------------------------------
-- Part 6: Authorization (Roles, GRANT & REVOKE)
-- ----------------------------------------------------------------------------

-- Create non-login roles for least-privilege access control
DO $$
BEGIN
    IF NOT EXISTS (SELECT 1 FROM pg_roles WHERE rolname = 'lab7_readonly') THEN
        CREATE ROLE lab7_readonly NOLOGIN;
    END IF;
    IF NOT EXISTS (SELECT 1 FROM pg_roles WHERE rolname = 'lab7_order_clerk') THEN
        CREATE ROLE lab7_order_clerk NOLOGIN;
    END IF;
END
$$;

GRANT USAGE ON SCHEMA lab7_shop TO lab7_readonly, lab7_order_clerk;
GRANT SELECT ON ALL TABLES IN SCHEMA lab7_shop TO lab7_readonly;

GRANT SELECT, INSERT, UPDATE ON orders, order_items TO lab7_order_clerk;
GRANT SELECT ON customers, products, v_active_products TO lab7_order_clerk;
GRANT USAGE, SELECT ON ALL SEQUENCES IN SCHEMA lab7_shop TO lab7_order_clerk;

-- Example of revoking a privilege
REVOKE UPDATE (total_amount) ON orders FROM lab7_order_clerk;
