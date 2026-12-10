-- ============================================================================
-- Laboratory Work 6: SQL JOINS (CSE1301 Databases)
-- ============================================================================

-- ----------------------------------------------------------------------------
-- Part 1: Database Setup
-- ----------------------------------------------------------------------------

-- Step 1.1: Create Sample Tables
CREATE TABLE employees (
    emp_id INT PRIMARY KEY,
    emp_name VARCHAR(50),
    dept_id INT,
    salary DECIMAL(10, 2)
);

CREATE TABLE departments (
    dept_id INT PRIMARY KEY,
    dept_name VARCHAR(50),
    location VARCHAR(50)
);

CREATE TABLE projects (
    project_id INT PRIMARY KEY,
    project_name VARCHAR(50),
    dept_id INT,
    budget DECIMAL(10, 2)
);

-- Step 1.2: Insert Sample Data
INSERT INTO employees (emp_id, emp_name, dept_id, salary) VALUES
(1, 'John Smith', 101, 50000),
(2, 'Jane Doe', 102, 60000),
(3, 'Mike Johnson', 101, 55000),
(4, 'Sarah Williams', 103, 65000),
(5, 'Tom Brown', NULL, 45000);

INSERT INTO departments (dept_id, dept_name, location) VALUES
(101, 'IT', 'Building A'),
(102, 'HR', 'Building B'),
(103, 'Finance', 'Building C'),
(104, 'Marketing', 'Building D');

INSERT INTO projects (project_id, project_name, dept_id, budget) VALUES
(1, 'Website Redesign', 101, 100000),
(2, 'Employee Training', 102, 50000),
(3, 'Budget Analysis', 103, 75000),
(4, 'Cloud Migration', 101, 150000),
(5, 'AI Research', NULL, 200000);


-- ----------------------------------------------------------------------------
-- Part 2: CROSS JOIN Exercises
-- ----------------------------------------------------------------------------

-- Exercise 2.1: Basic CROSS JOIN
-- Question: How many rows does the result contain?
-- Answer: 5 * 4 = 20 rows (Cartesian product of 5 employees and 4 departments).
SELECT e.emp_name, d.dept_name
FROM employees e
CROSS JOIN departments d;

-- Exercise 2.2: Alternative CROSS JOIN Syntax
-- a) Comma notation
SELECT e.emp_name, d.dept_name
FROM employees e, departments d;

-- b) INNER JOIN with TRUE condition
SELECT e.emp_name, d.dept_name
FROM employees e
INNER JOIN departments d ON TRUE;

-- Exercise 2.3: Practical CROSS JOIN (Availability Matrix)
SELECT e.emp_name, p.project_name
FROM employees e
CROSS JOIN projects p;


-- ----------------------------------------------------------------------------
-- Part 3: INNER JOIN Exercises
-- ----------------------------------------------------------------------------

-- Exercise 3.1: Basic INNER JOIN with ON
-- Question: How many rows are returned? Why is Tom Brown not included?
-- Answer: 4 rows are returned. Tom Brown has dept_id = NULL, and INNER JOIN excludes rows without matching keys.
SELECT e.emp_name, d.dept_name, d.location
FROM employees e
INNER JOIN departments d ON e.dept_id = d.dept_id;

-- Exercise 3.2: INNER JOIN with USING
-- Question: What's the difference in output columns compared to the ON version?
-- Answer: USING(dept_id) merges the join column into a single dept_id column instead of duplicating it (visible with SELECT *).
SELECT emp_name, dept_name, location
FROM employees
INNER JOIN departments USING (dept_id);

-- Exercise 3.3: NATURAL INNER JOIN
SELECT emp_name, dept_name, location
FROM employees
NATURAL INNER JOIN departments;

-- Exercise 3.4: Multi-table INNER JOIN
SELECT e.emp_name, d.dept_name, p.project_name
FROM employees e
INNER JOIN departments d ON e.dept_id = d.dept_id
INNER JOIN projects p ON d.dept_id = p.dept_id;


-- ----------------------------------------------------------------------------
-- Part 4: LEFT JOIN Exercises
-- ----------------------------------------------------------------------------

-- Exercise 4.1: Basic LEFT JOIN
-- Question: How is Tom Brown represented in the results?
-- Answer: Tom Brown appears with his emp_name and emp_dept (NULL), while dept_dept and dept_name are NULL.
SELECT e.emp_name, e.dept_id AS emp_dept, d.dept_id AS dept_dept, d.dept_name
FROM employees e
LEFT JOIN departments d ON e.dept_id = d.dept_id;

-- Exercise 4.2: LEFT JOIN with USING
SELECT emp_name, dept_id, dept_name
FROM employees
LEFT JOIN departments USING (dept_id);

-- Exercise 4.3: Find Unmatched Records
SELECT e.emp_name, e.dept_id
FROM employees e
LEFT JOIN departments d ON e.dept_id = d.dept_id
WHERE d.dept_id IS NULL;

-- Exercise 4.4: LEFT JOIN with Aggregation
SELECT d.dept_name, COUNT(e.emp_id) AS employee_count
FROM departments d
LEFT JOIN employees e ON d.dept_id = e.dept_id
GROUP BY d.dept_id, d.dept_name
ORDER BY employee_count DESC;


-- ----------------------------------------------------------------------------
-- Part 5: RIGHT JOIN Exercises
-- ----------------------------------------------------------------------------

-- Exercise 5.1: Basic RIGHT JOIN
SELECT e.emp_name, d.dept_name
FROM employees e
RIGHT JOIN departments d ON e.dept_id = d.dept_id;

-- Exercise 5.2: Convert to LEFT JOIN
SELECT e.emp_name, d.dept_name
FROM departments d
LEFT JOIN employees e ON d.dept_id = e.dept_id;

-- Exercise 5.3: Find Departments Without Employees
SELECT d.dept_name, d.location
FROM employees e
RIGHT JOIN departments d ON e.dept_id = d.dept_id
WHERE e.emp_id IS NULL;


-- ----------------------------------------------------------------------------
-- Part 6: FULL JOIN Exercises
-- ----------------------------------------------------------------------------

-- Exercise 6.1: Basic FULL JOIN
-- Question: Which records have NULL values on the left side? Which have NULL on the right side?
-- Answer: Left side (emp_name, emp_dept) is NULL for 'Marketing' (no employees). Right side (dept_dept, dept_name) is NULL for 'Tom Brown' (no department).
SELECT e.emp_name, e.dept_id AS emp_dept, d.dept_id AS dept_dept, d.dept_name
FROM employees e
FULL JOIN departments d ON e.dept_id = d.dept_id;

-- Exercise 6.2: FULL JOIN with Projects
SELECT d.dept_name, p.project_name, p.budget
FROM departments d
FULL JOIN projects p ON d.dept_id = p.dept_id;

-- Exercise 6.3: Find Orphaned Records
SELECT
    CASE
        WHEN e.emp_id IS NULL THEN 'Department without employees'
        WHEN d.dept_id IS NULL THEN 'Employee without department'
        ELSE 'Matched'
    END AS record_status,
    e.emp_name,
    d.dept_name
FROM employees e
FULL JOIN departments d ON e.dept_id = d.dept_id
WHERE e.emp_id IS NULL OR d.dept_id IS NULL;


-- ----------------------------------------------------------------------------
-- Part 7: ON vs WHERE Clause
-- ----------------------------------------------------------------------------

-- Exercise 7.1: Filtering in ON Clause (Outer Join)
SELECT e.emp_name, d.dept_name, e.salary
FROM employees e
LEFT JOIN departments d ON e.dept_id = d.dept_id AND d.location = 'Building A';

-- Exercise 7.2: Filtering in WHERE Clause (Outer Join)
-- Comparison: Query 1 (ON) filters before joining, keeping all employees (non-Building A get NULLs).
-- Query 2 (WHERE) filters after joining, removing employees not in Building A (acts like INNER JOIN).
SELECT e.emp_name, d.dept_name, e.salary
FROM employees e
LEFT JOIN departments d ON e.dept_id = d.dept_id
WHERE d.location = 'Building A';

-- Exercise 7.3: ON vs WHERE with INNER JOIN
-- Question: Is there any difference in results? Why or why not?
-- Answer: No difference. Both queries return only employees in Building A (John Smith, Mike Johnson), because INNER JOIN discards unmatched rows regardless of filter placement.
SELECT e.emp_name, d.dept_name, e.salary
FROM employees e
INNER JOIN departments d ON e.dept_id = d.dept_id AND d.location = 'Building A';

SELECT e.emp_name, d.dept_name, e.salary
FROM employees e
INNER JOIN departments d ON e.dept_id = d.dept_id
WHERE d.location = 'Building A';


-- ----------------------------------------------------------------------------
-- Part 8: Complex JOIN Scenarios
-- ----------------------------------------------------------------------------

-- Exercise 8.1: Multiple Joins with Different Types
SELECT
    d.dept_name,
    e.emp_name,
    e.salary,
    p.project_name,
    p.budget
FROM departments d
LEFT JOIN employees e ON d.dept_id = e.dept_id
LEFT JOIN projects p ON d.dept_id = p.dept_id
ORDER BY d.dept_name, e.emp_name;

-- Exercise 8.2: Self Join
ALTER TABLE employees ADD COLUMN manager_id INT;

UPDATE employees SET manager_id = 3 WHERE emp_id = 1;
UPDATE employees SET manager_id = 3 WHERE emp_id = 2;
UPDATE employees SET manager_id = NULL WHERE emp_id = 3;
UPDATE employees SET manager_id = 3 WHERE emp_id = 4;
UPDATE employees SET manager_id = 3 WHERE emp_id = 5;

SELECT
    e.emp_name AS employee,
    m.emp_name AS manager
FROM employees e
LEFT JOIN employees m ON e.manager_id = m.emp_id;

-- Exercise 8.3: Join with Subquery (Grouping + HAVING)
SELECT d.dept_name, AVG(e.salary) AS avg_salary
FROM departments d
INNER JOIN employees e ON d.dept_id = e.dept_id
GROUP BY d.dept_id, d.dept_name
HAVING AVG(e.salary) > 50000;


-- ----------------------------------------------------------------------------
-- Lab Questions & Answers
-- ----------------------------------------------------------------------------
/*
1. Difference between INNER JOIN and LEFT JOIN:
   INNER JOIN returns only matching rows from both tables. LEFT JOIN returns all rows from the left table and matching rows from the right table (filling unmatched right columns with NULL).

2. Practical scenario for CROSS JOIN:
   Generating all possible combinations, such as scheduling matrices (employees x shifts/projects), size-color product grids, or calendar date combinations.

3. Why filter position (ON vs WHERE) matters for outer joins but not inner joins:
   In outer joins, ON filters rows before the join (preserving all rows from the outer table), whereas WHERE filters the combined result after the join (eliminating rows where outer columns became NULL). In inner joins, unmatched rows are discarded anyway, so both produce identical results.

4. Result of SELECT COUNT(*) FROM table1 CROSS JOIN table2 (5 rows x 10 rows):
   50 rows.

5. How NATURAL JOIN determines join columns:
   It automatically matches all columns that share the exact same column name and compatible data types across both tables.

6. Potential risks of NATURAL JOIN:
   Adding a new column with a common name (e.g., 'created_at', 'status', 'name') to either table in the future will silently alter the join condition and break query logic.

7. Convert LEFT JOIN to RIGHT JOIN (SELECT * FROM A LEFT JOIN B ON A.id = B.id):
   SELECT * FROM B RIGHT JOIN A ON A.id = B.id;

8. When to use FULL OUTER JOIN:
   When you need to preserve all records from both tables regardless of matches—such as data reconciliation, auditing, or finding orphaned records on both sides simultaneously.
*/


-- ----------------------------------------------------------------------------
-- Additional Challenges (Optional)
-- ----------------------------------------------------------------------------

-- Challenge 1: Simulate FULL OUTER JOIN using UNION of LEFT and RIGHT joins
SELECT e.emp_name, e.dept_id AS emp_dept, d.dept_id AS dept_dept, d.dept_name
FROM employees e
LEFT JOIN departments d ON e.dept_id = d.dept_id
UNION
SELECT e.emp_name, e.dept_id AS emp_dept, d.dept_id AS dept_dept, d.dept_name
FROM employees e
RIGHT JOIN departments d ON e.dept_id = d.dept_id;

-- Challenge 2: Employees working in departments that have more than one project
SELECT DISTINCT e.emp_name, d.dept_name
FROM employees e
INNER JOIN departments d ON e.dept_id = d.dept_id
WHERE d.dept_id IN (
    SELECT dept_id
    FROM projects
    WHERE dept_id IS NOT NULL
    GROUP BY dept_id
    HAVING COUNT(project_id) > 1
);

-- Challenge 3: Hierarchical query showing organizational structure using self-joins
SELECT
    e.emp_name AS employee,
    m1.emp_name AS manager,
    m2.emp_name AS managers_manager
FROM employees e
LEFT JOIN employees m1 ON e.manager_id = m1.emp_id
LEFT JOIN employees m2 ON m1.manager_id = m2.emp_id;

-- Challenge 4: All pairs of employees who work in the same department
SELECT
    e1.emp_name AS employee_1,
    e2.emp_name AS employee_2,
    d.dept_name
FROM employees e1
INNER JOIN employees e2 ON e1.dept_id = e2.dept_id AND e1.emp_id < e2.emp_id
INNER JOIN departments d ON e1.dept_id = d.dept_id;
