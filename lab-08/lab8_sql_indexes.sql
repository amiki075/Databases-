-- ============================================================================
-- Laboratory Work 8: SQL Indexes (CSE1301 Databases - PostgreSQL)
-- ============================================================================

-- ----------------------------------------------------------------------------
-- Part 1: Database Setup
-- ----------------------------------------------------------------------------

DROP TABLE IF EXISTS projects CASCADE;
DROP TABLE IF EXISTS employees CASCADE;
DROP TABLE IF EXISTS departments CASCADE;

CREATE TABLE departments (
    dept_id INT PRIMARY KEY,
    dept_name VARCHAR(50),
    location VARCHAR(50)
);

CREATE TABLE employees (
    emp_id INT PRIMARY KEY,
    emp_name VARCHAR(100),
    dept_id INT,
    salary DECIMAL(10, 2),
    FOREIGN KEY (dept_id) REFERENCES departments(dept_id)
);

CREATE TABLE projects (
    proj_id INT PRIMARY KEY,
    proj_name VARCHAR(100),
    budget DECIMAL(12, 2),
    dept_id INT,
    FOREIGN KEY (dept_id) REFERENCES departments(dept_id)
);

INSERT INTO departments VALUES
(101, 'IT', 'Building A'),
(102, 'HR', 'Building B'),
(103, 'Operations', 'Building C');

INSERT INTO employees VALUES
(1, 'John Smith', 101, 50000),
(2, 'Jane Doe', 101, 55000),
(3, 'Mike Johnson', 102, 48000),
(4, 'Sarah Williams', 102, 52000),
(5, 'Tom Brown', 103, 60000);

INSERT INTO projects VALUES
(201, 'Website Redesign', 75000, 101),
(202, 'Database Migration', 120000, 101),
(203, 'HR System Upgrade', 50000, 102);


-- ----------------------------------------------------------------------------
-- Part 2: Creating Basic Indexes
-- ----------------------------------------------------------------------------

-- Exercise 2.1: Create a Simple B-tree Index
CREATE INDEX emp_salary_idx ON employees(salary);

SELECT indexname, indexdef
FROM pg_indexes
WHERE tablename = 'employees';
-- Question: How many indexes exist on the employees table?
-- Answer: 2 indexes exist on employees: the automatic B-tree index on PRIMARY KEY (employees_pkey) and emp_salary_idx.

-- Exercise 2.2: Create an Index on a Foreign Key
CREATE INDEX emp_dept_idx ON employees(dept_id);

SELECT * FROM employees WHERE dept_id = 101;
-- Question: Why is it beneficial to index foreign key columns?
-- Answer: Indexing foreign keys speeds up JOIN operations between tables and speeds up cascade/referential integrity checks when rows in the referenced parent table are updated or deleted.

-- Exercise 2.3: View Index Information
SELECT
    tablename,
    indexname,
    indexdef
FROM pg_indexes
WHERE schemaname = 'public'
ORDER BY tablename, indexname;
-- Question: List all the indexes you see. Which ones were created automatically?
-- Answer: Automatically created indexes are the PRIMARY KEY indexes: departments_pkey, employees_pkey, and projects_pkey (all B-tree indexes).


-- ----------------------------------------------------------------------------
-- Part 3: Multicolumn Indexes
-- ----------------------------------------------------------------------------

-- Exercise 3.1: Create a Multicolumn Index
CREATE INDEX emp_dept_salary_idx ON employees(dept_id, salary);

SELECT emp_name, salary
FROM employees
WHERE dept_id = 101 AND salary > 52000;
-- Question: Would this index be useful for a query that only filters by salary (without dept_id)? Why or why not?
-- Answer: Generally no (or less effectively) for a standard B-tree index scan because dept_id is the leading column; entries are ordered primarily by dept_id and only secondarily by salary within each department. PostgreSQL may still do an Index Full Scan or Bitmap Index Scan if cheaper than a Seq Scan on small tables.

-- Exercise 3.2: Understanding Column Order
CREATE INDEX emp_salary_dept_idx ON employees (salary, dept_id);

-- Query 1: Filters by dept_id first
SELECT * FROM employees WHERE dept_id = 102 AND salary > 50000;

-- Query 2: Filters by salary first
SELECT * FROM employees WHERE salary > 50000 AND dept_id = 102;
-- Question: Does the order of columns in a multicolumn index matter? Explain.
-- Answer: Yes, column order matters in B-tree indexes because the index is sorted by the first column, then the second, and so on. Equality or range conditions on leading columns narrow the search range most effectively; the query planner chooses whichever index best matches the filter predicates and selectivity.


-- ----------------------------------------------------------------------------
-- Part 4: Unique Indexes
-- ----------------------------------------------------------------------------

-- Exercise 4.1: Create a Unique Index
ALTER TABLE employees ADD COLUMN email VARCHAR(100);

UPDATE employees SET email = 'john.smith@company.com' WHERE emp_id = 1;
UPDATE employees SET email = 'jane.doe@company.com' WHERE emp_id = 2;
UPDATE employees SET email = 'mike.johnson@company.com' WHERE emp_id = 3;
UPDATE employees SET email = 'sarah.williams@company.com' WHERE emp_id = 4;
UPDATE employees SET email = 'tom.brown@company.com' WHERE emp_id = 5;

CREATE UNIQUE INDEX emp_email_unique_idx ON employees(email);

-- Test uniqueness violation (uncomment to test error):
-- INSERT INTO employees (emp_id, emp_name, dept_id, salary, email)
-- VALUES (6, 'New Employee', 101, 55000, 'john.smith@company.com');
-- Question: What error message did you receive?
-- Answer: ERROR: duplicate key value violates unique constraint "emp_email_unique_idx" (DETAIL: Key (email)=(john.smith@company.com) already exists.).

-- Exercise 4.2: Unique Index vs UNIQUE Constraint
ALTER TABLE employees ADD COLUMN phone VARCHAR(20) UNIQUE;

SELECT indexname, indexdef
FROM pg_indexes
WHERE tablename = 'employees' AND indexname LIKE '%phone%';
-- Question: Did PostgreSQL automatically create an index? What type of index?
-- Answer: Yes, PostgreSQL automatically created a unique B-tree index (employees_phone_key).


-- ----------------------------------------------------------------------------
-- Part 5: Indexes and Sorting
-- ----------------------------------------------------------------------------

-- Exercise 5.1: Create an Index for Sorting
CREATE INDEX emp_salary_desc_idx ON employees (salary DESC);

SELECT emp_name, salary
FROM employees
ORDER BY salary DESC;
-- Question: How does this index help with ORDER BY queries?
-- Answer: Because index entries are already stored in descending order of salary, PostgreSQL can read them directly in the requested order without performing an extra in-memory or disk sort step.

-- Exercise 5.2: Index with NULL Handling
CREATE INDEX proj_budget_nulls_first_idx ON projects(budget NULLS FIRST);

SELECT proj_name, budget
FROM projects
ORDER BY budget NULLS FIRST;


-- ----------------------------------------------------------------------------
-- Part 6: Indexes on Expressions
-- ----------------------------------------------------------------------------

-- Exercise 6.1: Create a Function-Based Index
CREATE INDEX emp_name_lower_idx ON employees (LOWER(emp_name));

SELECT * FROM employees WHERE LOWER(emp_name) = 'john smith';
-- Question: Without this index, how would PostgreSQL search for names case-insensitively?
-- Answer: Without an expression index on LOWER(emp_name), PostgreSQL would have to perform a sequential scan (Seq Scan) over the entire table, evaluating LOWER(emp_name) for every row.

-- Exercise 6.2: Index on Calculated Values
ALTER TABLE employees ADD COLUMN hire_date DATE;

UPDATE employees SET hire_date = '2020-01-15' WHERE emp_id = 1;
UPDATE employees SET hire_date = '2019-06-20' WHERE emp_id = 2;
UPDATE employees SET hire_date = '2021-03-10' WHERE emp_id = 3;
UPDATE employees SET hire_date = '2020-11-05' WHERE emp_id = 4;
UPDATE employees SET hire_date = '2018-08-25' WHERE emp_id = 5;

CREATE INDEX emp_hire_year_idx ON employees(EXTRACT(YEAR FROM hire_date));

SELECT emp_name, hire_date
FROM employees
WHERE EXTRACT(YEAR FROM hire_date) = 2020;


-- ----------------------------------------------------------------------------
-- Part 7: Managing Indexes
-- ----------------------------------------------------------------------------

-- Exercise 7.1: Rename an Index
ALTER INDEX emp_salary_idx RENAME TO employees_salary_index;

SELECT indexname FROM pg_indexes WHERE tablename = 'employees';

-- Exercise 7.2: Drop Unused Indexes
DROP INDEX emp_salary_dept_idx;
-- Question: Why might you want to drop an index?
-- Answer: Dropping unused or redundant indexes saves disk space and speeds up write operations (INSERT, UPDATE, DELETE) because PostgreSQL no longer has to maintain those index structures.

-- Exercise 7.3: Reindex
REINDEX INDEX employees_salary_index;
-- Question: When is REINDEX useful?
-- Answer: REINDEX is useful after bulk INSERT operations, when an index becomes bloated from many updates/deletes, or if an index becomes corrupted or needs space reclaimed.


-- ----------------------------------------------------------------------------
-- Part 8: Practical Scenarios
-- ----------------------------------------------------------------------------

-- Exercise 8.1: Optimize a Slow Query
CREATE INDEX emp_salary_filter_idx ON employees(salary) WHERE salary > 50000;
-- Foreign key index emp_dept_idx already exists from Exercise 2.2.
-- Descending salary index emp_salary_desc_idx already exists from Exercise 5.1.

SELECT e.emp_name, e.salary, d.dept_name
FROM employees e
JOIN departments d ON e.dept_id = d.dept_id
WHERE e.salary > 50000
ORDER BY e.salary DESC;

-- Exercise 8.2: Partial Index
CREATE INDEX proj_high_budget_idx ON projects(budget)
WHERE budget > 80000;

SELECT proj_name, budget
FROM projects
WHERE budget > 80000;
-- Question: What's the advantage of a partial index compared to a regular index?
-- Answer: A partial index is smaller on disk and faster to maintain and scan because it only indexes rows that satisfy the WHERE predicate rather than the entire table.

-- Exercise 8.3: Analyze Index Usage
EXPLAIN SELECT * FROM employees WHERE salary > 52000;
-- Question: Does the output show an "Index Scan" or a "Seq Scan" (Sequential Scan)? What does this tell you?
-- Answer: On a tiny 5-row table, PostgreSQL's cost-based planner often chooses a Seq Scan because reading all few pages directly is cheaper than random index I/O plus heap fetches; on larger tables or selective queries, it chooses an Index Scan or Bitmap Index Scan.


-- ----------------------------------------------------------------------------
-- Part 9: Index Types Comparison
-- ----------------------------------------------------------------------------

-- Exercise 9.1: Create a Hash Index
CREATE INDEX dept_name_hash_idx ON departments USING HASH (dept_name);

SELECT * FROM departments WHERE dept_name = 'IT';
-- Question: When should you use a HASH index instead of a B-tree index?
-- Answer: Hash indexes only support simple equality (=) comparisons, whereas B-tree supports equality, ranges (<, <=, >, >=), BETWEEN, IN, LIKE/pattern matching, and ORDER BY. In practice, B-tree is preferred in most cases, and Hash is only considered for large keys with strict equality lookups where B-tree index size/maintenance trade-offs favor it.

-- Exercise 9.2: Compare Index Types
CREATE INDEX proj_name_btree_idx ON projects(proj_name);
CREATE INDEX proj_name_hash_idx ON projects USING HASH (proj_name);

-- Equality search (both can be used)
SELECT * FROM projects WHERE proj_name = 'Website Redesign';

-- Range search (only B-tree can be used)
SELECT * FROM projects WHERE proj_name > 'Database';


-- ----------------------------------------------------------------------------
-- Part 10: Cleanup and Best Practices
-- ----------------------------------------------------------------------------

-- Exercise 10.1: Review All Indexes
SELECT
    schemaname,
    tablename,
    indexname,
    pg_size_pretty(pg_relation_size(indexname::regclass)) AS index_size
FROM pg_indexes
WHERE schemaname = 'public'
ORDER BY tablename, indexname;
-- Question: Which index is the largest? Why?
-- Answer: Primary key and multicolumn/expression indexes generally take at least one 8 KB page (or more with larger key data/tuples), while empty/small indexes occupy minimal pages; exact largest index depends on column data types, row count, and bloat in your database.

-- Exercise 10.2: Drop Unnecessary Indexes
DROP INDEX IF EXISTS proj_name_hash_idx;

-- Exercise 10.3: Document Your Indexes
CREATE OR REPLACE VIEW index_documentation AS
SELECT
    tablename,
    indexname,
    indexdef,
    'Improves salary-based queries' AS purpose
FROM pg_indexes
WHERE schemaname = 'public'
AND indexname LIKE '%salary%';

SELECT * FROM index_documentation;


-- ----------------------------------------------------------------------------
-- Summary Questions & Answers
-- ----------------------------------------------------------------------------
/*
1. Default index type in PostgreSQL:
   B-tree.

2. Three scenarios where you should create an index:
   - Columns frequently used in WHERE filter conditions (equality or range).
   - Foreign key columns and columns frequently used in JOIN conditions.
   - Columns frequently used in ORDER BY sorting or UNIQUE constraints.

3. Two scenarios where you should NOT create an index:
   - Small tables where a sequential scan is already fast and index overhead is unnecessary.
   - Columns with heavy write workloads (frequent INSERT/UPDATE/DELETE) and low selectivity (e.g., boolean flags) unless covered by a selective partial index.

4. What happens to indexes when you INSERT, UPDATE, or DELETE data:
   PostgreSQL must update all affected indexes on the table to keep them consistent—inserting new index entries, marking/removing old entries, and potentially causing index bloat or page splits—which adds write overhead.

5. How can you check if a query is using an index:
   Run EXPLAIN or EXPLAIN ANALYZE before the query and inspect the execution plan for Index Scan, Index Only Scan, or Bitmap Index Scan (vs. Seq Scan).
*/


-- ----------------------------------------------------------------------------
-- Additional Challenges (Optional)
-- ----------------------------------------------------------------------------

-- Challenge 1: Index to optimize finding employees hired in a specific month
CREATE INDEX emp_hire_month_idx ON employees (EXTRACT(MONTH FROM hire_date));

-- Challenge 2: Composite unique index on dept_id and email in employees table
CREATE UNIQUE INDEX emp_dept_email_unique_idx ON employees (dept_id, email);

-- Challenge 3: EXPLAIN ANALYZE comparison
EXPLAIN ANALYZE SELECT * FROM employees WHERE salary > 52000;

-- Challenge 4: Covering index (INCLUDE) for a specific query
CREATE INDEX emp_dept_covering_idx ON employees (dept_id) INCLUDE (emp_name, salary);
