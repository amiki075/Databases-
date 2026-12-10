-- ============================================================================
-- Laboratory Work 10: Advanced SQL - Triggers, Recursive Queries,
--                      Window Functions & Query Optimization
-- Course: CSE1301 Databases (PostgreSQL)
-- ============================================================================
-- Note: In the syllabus (Week #13 - Week #14, Lab #10), Advanced SQL covers:
--   Functions and Procedures, Triggers, Recursive Queries,
--   Advanced Aggregation Features, Window Functions,
--   Query Optimization and Performance Tuning.
-- Because the Lab 10 PDF document was not attached in this session, this file
-- provides a complete, self-contained PostgreSQL script covering every
-- Advanced SQL topic required by the syllabus with ready-to-run tables,
-- triggers, recursive CTEs, advanced grouping (GROUPING SETS, ROLLUP, CUBE),
-- window functions (ROW_NUMBER, RANK, DENSE_RANK, LAG/LEAD, running totals),
-- and query optimization/tuning examples.
-- ============================================================================


-- ----------------------------------------------------------------------------
-- Part 1: Database Setup
-- ----------------------------------------------------------------------------

DROP SCHEMA IF EXISTS lab10_advanced CASCADE;
CREATE SCHEMA lab10_advanced;
SET search_path TO lab10_advanced, public;

CREATE TABLE employees (
    emp_id INT PRIMARY KEY,
    emp_name VARCHAR(80) NOT NULL,
    department VARCHAR(40) NOT NULL,
    manager_id INT REFERENCES employees(emp_id),
    salary NUMERIC(10, 2) NOT NULL CHECK (salary > 0),
    updated_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

CREATE TABLE salary_audit (
    audit_id SERIAL PRIMARY KEY,
    emp_id INT NOT NULL,
    old_salary NUMERIC(10, 2),
    new_salary NUMERIC(10, 2),
    changed_by TEXT NOT NULL DEFAULT CURRENT_USER,
    changed_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

CREATE TABLE sales (
    sale_id SERIAL PRIMARY KEY,
    emp_id INT NOT NULL REFERENCES employees(emp_id),
    region VARCHAR(40) NOT NULL,
    category VARCHAR(40) NOT NULL,
    sale_date DATE NOT NULL,
    amount NUMERIC(10, 2) NOT NULL CHECK (amount >= 0)
);

INSERT INTO employees (emp_id, emp_name, department, manager_id, salary) VALUES
(1, 'Aibek Kuralbayev',  'Executive',   NULL, 250000.00),
(2, 'Dilyara Akhmetova', 'Engineering', 1,    180000.00),
(3, 'Sholpan Saimassayeva', 'Analytics', 1,   175000.00),
(4, 'Assel Smaiyl',      'Engineering', 2,    130000.00),
(5, 'Tolendi Nurzhigit', 'Engineering', 2,    130000.00),
(6, 'Aisha Nurlanova',   'Analytics',   3,    115000.00),
(7, 'Daniyar Serik',     'Analytics',   3,    105000.00);

INSERT INTO sales (emp_id, region, category, sale_date, amount) VALUES
(4, 'Almaty',   'Cloud',    DATE '2026-09-05', 12000.00),
(4, 'Almaty',   'Database', DATE '2026-09-18', 18000.00),
(5, 'Astana',   'Cloud',    DATE '2026-09-22', 15000.00),
(5, 'Astana',   'Security', DATE '2026-10-04', 21000.00),
(6, 'Almaty',   'Database', DATE '2026-10-12', 14000.00),
(6, 'Shymkent', 'Analytics',DATE '2026-10-25', 16500.00),
(7, 'Astana',   'Analytics',DATE '2026-11-03', 19000.00),
(7, 'Almaty',   'Cloud',    DATE '2026-11-19', 22500.00);


-- ----------------------------------------------------------------------------
-- Part 2: Triggers & Trigger Functions
-- ----------------------------------------------------------------------------

-- 2.1: BEFORE UPDATE trigger to automatically maintain updated_at timestamp
CREATE OR REPLACE FUNCTION trg_set_updated_at()
RETURNS TRIGGER AS $$
BEGIN
    NEW.updated_at := NOW();
    RETURN NEW;
END;
$$ LANGUAGE plpgsql;

CREATE TRIGGER before_employee_update_timestamp
BEFORE UPDATE ON employees
FOR EACH ROW
EXECUTE FUNCTION trg_set_updated_at();

-- 2.2: AFTER UPDATE trigger to audit salary changes
CREATE OR REPLACE FUNCTION trg_log_salary_change()
RETURNS TRIGGER AS $$
BEGIN
    IF NEW.salary IS DISTINCT FROM OLD.salary THEN
        INSERT INTO salary_audit (emp_id, old_salary, new_salary)
        VALUES (NEW.emp_id, OLD.salary, NEW.salary);
    END IF;
    RETURN NEW;
END;
$$ LANGUAGE plpgsql;

CREATE TRIGGER after_employee_salary_update
AFTER UPDATE OF salary ON employees
FOR EACH ROW
EXECUTE FUNCTION trg_log_salary_change();

-- Test triggers
UPDATE employees SET salary = 140000.00 WHERE emp_id = 4;
SELECT * FROM salary_audit;


-- ----------------------------------------------------------------------------
-- Part 3: Recursive Queries (WITH RECURSIVE)
-- ----------------------------------------------------------------------------

-- 3.1: Organizational hierarchy traversal (top-down reporting chain)
WITH RECURSIVE org_hierarchy AS (
    -- Anchor member: top-level executive(s)
    SELECT
        emp_id,
        emp_name,
        department,
        manager_id,
        1 AS level,
        emp_name::TEXT AS reporting_path
    FROM employees
    WHERE manager_id IS NULL

    UNION ALL

    -- Recursive member: direct reports
    SELECT
        e.emp_id,
        e.emp_name,
        e.department,
        e.manager_id,
        oh.level + 1,
        oh.reporting_path || ' -> ' || e.emp_name
    FROM employees e
    INNER JOIN org_hierarchy oh ON e.manager_id = oh.emp_id
)
SELECT emp_id, emp_name, department, level, reporting_path
FROM org_hierarchy
ORDER BY level, emp_id;

-- 3.2: Recursive sequence / date series generator
WITH RECURSIVE month_series AS (
    SELECT DATE '2026-09-01' AS month_start
    UNION ALL
    SELECT (month_start + INTERVAL '1 month')::DATE
    FROM month_series
    WHERE month_start < DATE '2026-12-01'
)
SELECT
    ms.month_start,
    COALESCE(SUM(s.amount), 0.00) AS monthly_revenue
FROM month_series ms
LEFT JOIN sales s
    ON DATE_TRUNC('month', s.sale_date)::DATE = ms.month_start
GROUP BY ms.month_start
ORDER BY ms.month_start;


-- ----------------------------------------------------------------------------
-- Part 4: Advanced Aggregation Features (GROUPING SETS, ROLLUP, CUBE)
-- ----------------------------------------------------------------------------

-- 4.1: ROLLUP (hierarchical subtotals: region -> category -> grand total)
SELECT
    COALESCE(region, 'ALL REGIONS') AS region,
    COALESCE(category, 'ALL CATEGORIES') AS category,
    COUNT(*) AS deals_count,
    SUM(amount) AS total_sales
FROM sales
GROUP BY ROLLUP (region, category)
ORDER BY region NULLS LAST, category NULLS LAST;

-- 4.2: CUBE (all combinations of region and category)
SELECT
    region,
    category,
    GROUPING(region) AS grp_region,
    GROUPING(category) AS grp_category,
    SUM(amount) AS total_sales
FROM sales
GROUP BY CUBE (region, category)
ORDER BY grp_region, grp_category, region, category;

-- 4.3: GROUPING SETS (custom aggregation levels)
SELECT
    region,
    category,
    SUM(amount) AS total_sales
FROM sales
GROUP BY GROUPING SETS (
    (region),
    (category),
    ()
);


-- ----------------------------------------------------------------------------
-- Part 5: Window Functions
-- ----------------------------------------------------------------------------

-- 5.1: Ranking functions (ROW_NUMBER, RANK, DENSE_RANK) within departments
SELECT
    emp_id,
    emp_name,
    department,
    salary,
    ROW_NUMBER() OVER (PARTITION BY department ORDER BY salary DESC, emp_id) AS row_num,
    RANK()       OVER (PARTITION BY department ORDER BY salary DESC) AS dept_rank,
    DENSE_RANK() OVER (PARTITION BY department ORDER BY salary DESC) AS dept_dense_rank
FROM employees
ORDER BY department, salary DESC, emp_id;

-- 5.2: Running totals, moving averages, and LAG/LEAD comparison on sales
SELECT
    sale_id,
    region,
    sale_date,
    amount,
    SUM(amount) OVER (
        PARTITION BY region
        ORDER BY sale_date, sale_id
        ROWS BETWEEN UNBOUNDED PRECEDING AND CURRENT ROW
    ) AS region_running_total,
    ROUND(AVG(amount) OVER (
        ORDER BY sale_date, sale_id
        ROWS BETWEEN 1 PRECEDING AND 1 FOLLOWING
    ), 2) AS moving_avg_3_deals,
    LAG(amount)  OVER (PARTITION BY region ORDER BY sale_date, sale_id) AS prev_region_sale,
    LEAD(amount) OVER (PARTITION BY region ORDER BY sale_date, sale_id) AS next_region_sale
FROM sales
ORDER BY region, sale_date, sale_id;


-- ----------------------------------------------------------------------------
-- Part 6: Query Optimization and Performance Tuning
-- ----------------------------------------------------------------------------

-- Create composite index tailored to frequent region + date range queries
CREATE INDEX idx_sales_region_date_amount
    ON sales (region, sale_date)
    INCLUDE (amount);

ANALYZE employees;
ANALYZE sales;

-- Inspect execution plan and actual runtime statistics
EXPLAIN (ANALYZE, BUFFERS)
SELECT region, SUM(amount)
FROM sales
WHERE region = 'Almaty'
  AND sale_date >= DATE '2026-09-01'
GROUP BY region;
