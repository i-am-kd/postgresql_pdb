-- ============================================================
-- POSTGRESQL PRACTICE QUERY WORKBOOK
-- Beginner → Intermediate → Advanced
-- ============================================================

-- ============================================================
-- SECTION 1: BEGINNER (Basic SELECT, JOINs, Aggregations)
-- ============================================================

-- 1.1 Basic SELECT with filtering and sorting
-- List all active employees in Engineering, ordered by salary descending
SELECT e.first_name, e.last_name, e.title, e.salary
FROM employees e
JOIN departments d ON e.dept_id = d.dept_id
WHERE d.dept_name = 'Engineering' AND e.is_active = TRUE
ORDER BY e.salary DESC;

-- 1.2 Aggregate functions with GROUP BY and HAVING
-- Find departments with average salary above $80,000
SELECT d.dept_name, 
       COUNT(e.emp_id) AS employee_count,
       ROUND(AVG(e.salary), 2) AS avg_salary,
       MAX(e.salary) AS max_salary,
       MIN(e.salary) AS min_salary
FROM employees e
JOIN departments d ON e.dept_id = d.dept_id
WHERE e.is_active = TRUE
GROUP BY d.dept_name
HAVING AVG(e.salary) > 80000
ORDER BY avg_salary DESC;

-- 1.3 Multiple JOINs
-- Show all employees with their department, assigned projects, and role
SELECT e.first_name, e.last_name, d.dept_name, p.project_name, ep.role, ep.hours_per_week
FROM employees e
JOIN departments d ON e.dept_id = d.dept_id
LEFT JOIN employee_projects ep ON e.emp_id = ep.emp_id
LEFT JOIN projects p ON ep.project_id = p.project_id
ORDER BY e.last_name, p.project_name;

-- 1.4 Subquery in WHERE
-- Find employees who earn more than their department average
SELECT e.first_name, e.last_name, e.salary, d.dept_name
FROM employees e
JOIN departments d ON e.dept_id = d.dept_id
WHERE e.salary > (
    SELECT AVG(salary) FROM employees WHERE dept_id = e.dept_id
)
ORDER BY d.dept_name, e.salary DESC;

-- 1.5 CASE expressions
-- Categorize employees by salary bands
SELECT first_name, last_name, title, salary,
    CASE 
        WHEN salary < 60000 THEN 'Entry Level'
        WHEN salary < 100000 THEN 'Mid Level'
        WHEN salary < 150000 THEN 'Senior Level'
        ELSE 'Executive Level'
    END AS salary_band
FROM employees
ORDER BY salary DESC;

-- 1.6 Date functions
-- Find employees hired in the last 2 years and their tenure
SELECT first_name, last_name, hire_date,
    EXTRACT(YEAR FROM AGE(CURRENT_DATE, hire_date)) AS years_employed,
    EXTRACT(MONTH FROM AGE(CURRENT_DATE, hire_date)) AS months_employed
FROM employees
WHERE hire_date >= CURRENT_DATE - INTERVAL '2 years'
ORDER BY hire_date DESC;

-- 1.7 String functions and pattern matching
-- Find employees whose email domain matches a pattern
SELECT first_name, last_name, email,
    SPLIT_PART(email, '@', 1) AS username,
    SPLIT_PART(email, '@', 2) AS domain
FROM employees
WHERE email LIKE '%@company.com'
ORDER BY last_name;

-- 1.8 Calculated columns
-- Calculate total revenue per sale with discount applied
SELECT sale_id, product_name, region, quantity, unit_price, discount,
    quantity * unit_price AS gross_revenue,
    quantity * unit_price * (1 - discount) AS net_revenue
FROM sales
ORDER BY net_revenue DESC
LIMIT 20;

-- ============================================================
-- SECTION 2: INTERMEDIATE (CTEs, Window Functions, JSONB)
-- ============================================================

-- 2.1 Common Table Expression (CTE)
-- Find top 3 highest-paid employees per department
WITH ranked_employees AS (
    SELECT e.*, d.dept_name,
        RANK() OVER (PARTITION BY e.dept_id ORDER BY e.salary DESC) AS dept_rank
    FROM employees e
    JOIN departments d ON e.dept_id = d.dept_id
)
SELECT dept_name, first_name, last_name, title, salary, dept_rank
FROM ranked_employees
WHERE dept_rank <= 3
ORDER BY dept_name, dept_rank;

-- 2.2 Recursive CTE
-- Generate a date series and calculate running metrics
WITH RECURSIVE date_series AS (
    SELECT '2024-01-01'::DATE AS dt
    UNION ALL
    SELECT dt + 1 FROM date_series WHERE dt < '2024-01-31'
)
SELECT dt, EXTRACT(DOW FROM dt) AS day_of_week,
    TO_CHAR(dt, 'Day') AS day_name
FROM date_series;

-- 2.3 Window Functions - Running Totals
-- Calculate running total of sales by region over time
SELECT sale_date, region, 
    SUM(quantity * unit_price * (1 - discount)) AS daily_revenue,
    SUM(SUM(quantity * unit_price * (1 - discount))) OVER (
        PARTITION BY region ORDER BY sale_date
    ) AS running_total
FROM sales
GROUP BY sale_date, region
ORDER BY region, sale_date;

-- 2.4 Window Functions - LEAD/LAG
-- Compare each employee's salary to the next highest in their department
SELECT first_name, last_name, dept_id, salary,
    LAG(salary) OVER (PARTITION BY dept_id ORDER BY salary) AS prev_salary,
    LEAD(salary) OVER (PARTITION BY dept_id ORDER BY salary) AS next_salary,
    salary - LAG(salary) OVER (PARTITION BY dept_id ORDER BY salary) AS diff_from_prev
FROM employees
ORDER BY dept_id, salary;

-- 2.5 Window Functions - FIRST_VALUE / LAST_VALUE
-- Show the highest and lowest salary in each department alongside each employee
SELECT first_name, last_name, dept_id, salary,
    FIRST_VALUE(salary) OVER (PARTITION BY dept_id ORDER BY salary DESC) AS dept_highest,
    LAST_VALUE(salary) OVER (
        PARTITION BY dept_id 
        ORDER BY salary DESC 
        ROWS BETWEEN UNBOUNDED PRECEDING AND UNBOUNDED FOLLOWING
    ) AS dept_lowest
FROM employees;

-- 2.6 Window Functions - NTILE
-- Divide employees into quartiles by salary within each department
SELECT first_name, last_name, dept_id, salary,
    NTILE(4) OVER (PARTITION BY dept_id ORDER BY salary DESC) AS salary_quartile
FROM employees
ORDER BY dept_id, salary_quartile, salary DESC;

-- 2.7 JSONB queries
-- Find products with specific specs using JSONB operators
SELECT product_id, product_name, base_price, stock_quantity, specs
FROM products
WHERE specs @> '{"color": "Red"}'
ORDER BY base_price DESC;

-- 2.8 JSONB aggregation and extraction
-- Aggregate product stats by color from JSONB
SELECT specs->>'color' AS color,
    COUNT(*) AS product_count,
    ROUND(AVG(base_price), 2) AS avg_price,
    MIN((specs->>'warranty_months')::INT) AS min_warranty,
    MAX((specs->>'warranty_months')::INT) AS max_warranty
FROM products
GROUP BY specs->>'color'
ORDER BY avg_price DESC;

-- 2.9 JSONB array containment
-- Find products tagged with both 'sale' and 'popular'
SELECT product_id, product_name, specs->'tags' AS tags
FROM products
WHERE specs->'tags' @> '["sale", "popular"]';

-- 2.10 Complex CTE with multiple references
-- Calculate monthly order summary with MoM growth
WITH monthly_orders AS (
    SELECT 
        DATE_TRUNC('month', order_date) AS month,
        COUNT(*) AS order_count,
        SUM(oi.quantity * oi.unit_price) AS total_revenue
    FROM orders o
    JOIN order_items oi ON o.order_id = oi.order_id
    GROUP BY DATE_TRUNC('month', order_date)
)
SELECT month, order_count, total_revenue,
    LAG(total_revenue) OVER (ORDER BY month) AS prev_month_revenue,
    ROUND(
        (total_revenue - LAG(total_revenue) OVER (ORDER BY month)) / 
        NULLIF(LAG(total_revenue) OVER (ORDER BY month), 0) * 100, 2
    ) AS mom_growth_pct
FROM monthly_orders
ORDER BY month;

-- 2.11 CROSS JOIN and UNNEST
-- Expand product tags into rows for analysis
SELECT p.product_id, p.product_name, tag
FROM products p
CROSS JOIN LATERAL UNNEST(p.specs->'tags') AS tag
ORDER BY p.product_id;

-- ============================================================
-- SECTION 3: ADVANCED (Partitioning, Full-Text Search, Triggers, Optimization)
-- ============================================================

-- 3.1 Partition pruning demonstration
-- Query only January 2024 partition (check EXPLAIN to see partition pruning)
EXPLAIN (ANALYZE, BUFFERS, FORMAT TEXT)
SELECT * FROM sensor_readings
WHERE reading_ts >= '2024-01-01' AND reading_ts < '2024-02-01'
AND reading_type = 'temperature';

-- 3.2 Time-series aggregation with date_trunc
-- Hourly average readings by sensor type
SELECT 
    DATE_TRUNC('hour', reading_ts) AS hour,
    reading_type,
    location,
    COUNT(*) AS reading_count,
    ROUND(AVG(reading_value), 2) AS avg_value,
    MIN(reading_value) AS min_value,
    MAX(reading_value) AS max_value
FROM sensor_readings
WHERE reading_ts >= '2024-06-01' AND reading_ts < '2024-07-01'
GROUP BY DATE_TRUNC('hour', reading_ts), reading_type, location
ORDER BY hour, reading_type;

-- 3.3 Full-text search with ranking
-- Search documents for 'performance' and rank by relevance
SELECT doc_id, title, author, rating, view_count,
    ts_rank(search_vector, query) AS rank
FROM documents,
    to_tsquery('english', 'performance & optimization') query
WHERE search_vector @@ query
ORDER BY rank DESC;

-- 3.4 Full-text search with highlighting
-- Highlight matching terms in search results
SELECT title,
    ts_headline('english', content, 
        to_tsquery('english', 'replication | partitioning'),
        'StartSel=<b>, StopSel=</b>, MaxWords=50, MinWords=10'
    ) AS highlighted_content
FROM documents
WHERE search_vector @@ to_tsquery('english', 'replication | partitioning');

-- 3.5 Array operations
-- Find documents with specific tag combinations
SELECT doc_id, title, tags,
    array_length(tags, 1) AS tag_count,
    tags && ARRAY['postgresql', 'performance'] AS has_relevant_tags
FROM documents
WHERE tags && ARRAY['postgresql', 'performance']
ORDER BY rating DESC;

-- 3.6 Array aggregation with FILTER
-- Create a summary of tags per author
SELECT author,
    array_agg(DISTINCT tag) FILTER (WHERE tag LIKE 'p%') AS p_tags,
    COUNT(*) AS doc_count
FROM documents d
CROSS JOIN LATERAL UNNEST(d.tags) AS tag
GROUP BY author
HAVING COUNT(*) > 1;

-- 3.7 LATERAL JOIN for complex calculations
-- Calculate each employee's sales performance vs their monthly targets
WITH emp_monthly_sales AS (
    SELECT emp_id,
        EXTRACT(YEAR FROM sale_date)::INT AS yr,
        EXTRACT(MONTH FROM sale_date)::INT AS mn,
        SUM(quantity * unit_price * (1 - discount)) AS actual_sales
    FROM sales
    GROUP BY emp_id, EXTRACT(YEAR FROM sale_date), EXTRACT(MONTH FROM sale_date)
)
SELECT e.first_name, e.last_name, ms.yr, ms.mn,
    ms.actual_sales, st.target_amount,
    ROUND((ms.actual_sales / NULLIF(st.target_amount, 0)) * 100, 2) AS achievement_pct
FROM emp_monthly_sales ms
JOIN employees e ON ms.emp_id = e.emp_id
LEFT JOIN sales_targets st ON ms.emp_id = st.emp_id 
    AND ms.yr = st.target_year AND ms.mn = st.target_month
WHERE ms.yr = 2024 AND ms.mn = 1
ORDER BY achievement_pct DESC NULLS LAST;

-- 3.8 EXCEPT / INTERSECT set operations
-- Find employees who made sales but have no project assignments
SELECT emp_id, first_name, last_name FROM employees
WHERE emp_id IN (SELECT DISTINCT emp_id FROM sales)
EXCEPT
SELECT e.emp_id, e.first_name, e.last_name FROM employees e
JOIN employee_projects ep ON e.emp_id = ep.emp_id;

-- 3.9 Correlated subquery with EXISTS
-- Find departments that have at least one employee earning over $150K
SELECT d.dept_name, d.budget
FROM departments d
WHERE EXISTS (
    SELECT 1 FROM employees e 
    WHERE e.dept_id = d.dept_id AND e.salary > 150000
);

-- 3.10 Pivot-like query using FILTER
-- Show order counts by status per region
SELECT shipping_region,
    COUNT(*) FILTER (WHERE status = 'pending') AS pending,
    COUNT(*) FILTER (WHERE status = 'processing') AS processing,
    COUNT(*) FILTER (WHERE status = 'shipped') AS shipped,
    COUNT(*) FILTER (WHERE status = 'delivered') AS delivered,
    COUNT(*) FILTER (WHERE status = 'cancelled') AS cancelled,
    COUNT(*) FILTER (WHERE status = 'returned') AS returned
FROM orders
GROUP BY shipping_region
ORDER BY shipping_region;

-- 3.11 Materialized View simulation
-- Create a summary table (run as CREATE TABLE or CREATE MATERIALIZED VIEW)
CREATE TABLE IF NOT EXISTS sales_summary AS
SELECT 
    e.emp_id,
    e.first_name || ' ' || e.last_name AS full_name,
    d.dept_name,
    COUNT(s.sale_id) AS total_sales,
    SUM(s.quantity) AS total_quantity,
    ROUND(SUM(s.quantity * s.unit_price * (1 - s.discount)), 2) AS total_revenue,
    ROUND(AVG(s.quantity * s.unit_price * (1 - s.discount)), 2) AS avg_sale_value
FROM employees e
JOIN departments d ON e.dept_id = d.dept_id
LEFT JOIN sales s ON e.emp_id = s.emp_id
GROUP BY e.emp_id, e.first_name, e.last_name, d.dept_name;

-- Query the summary
SELECT * FROM sales_summary WHERE total_revenue > 50000 ORDER BY total_revenue DESC;

-- 3.12 Advanced window frame specification
-- Calculate 3-month moving average of sensor readings
SELECT sensor_id, reading_type, reading_ts, reading_value,
    AVG(reading_value) OVER (
        PARTITION BY sensor_id, reading_type
        ORDER BY reading_ts
        ROWS BETWEEN 90 PRECEDING AND CURRENT ROW
    ) AS moving_avg_90d
FROM sensor_readings
WHERE reading_type = 'temperature'
ORDER BY sensor_id, reading_ts;

-- 3.13 Recursive CTE for hierarchical data (simulated org chart)
WITH RECURSIVE org_hierarchy AS (
    -- Anchor: top-level managers (simulated)
    SELECT emp_id, first_name, last_name, title, dept_id, 1 AS level,
        first_name || ' ' || last_name AS path
    FROM employees
    WHERE title LIKE '%Manager%' AND emp_id <= 10

    UNION ALL

    -- Recursive: employees in same department (simplified hierarchy)
    SELECT e.emp_id, e.first_name, e.last_name, e.title, e.dept_id, oh.level + 1,
        oh.path || ' -> ' || e.first_name || ' ' || e.last_name
    FROM employees e
    JOIN org_hierarchy oh ON e.dept_id = oh.dept_id
    WHERE e.emp_id > oh.emp_id AND oh.level < 3
)
SELECT * FROM org_hierarchy ORDER BY level, path;

-- 3.14 Trigger simulation (manual audit log insertion)
-- Simulate an UPDATE on employees and log it
BEGIN;
UPDATE employees SET salary = salary * 1.05 WHERE emp_id = 1;
INSERT INTO audit_logs (table_name, operation, record_id, old_values, new_values, changed_by)
VALUES ('employees', 'UPDATE', 1, '{"salary": 95000}', '{"salary": 99750}', 'admin_user');
COMMIT;

-- Query the audit trail
SELECT * FROM audit_logs WHERE table_name = 'employees' ORDER BY changed_at DESC;

-- 3.15 Query optimization with EXPLAIN ANALYZE
-- Compare indexed vs non-indexed query performance
EXPLAIN (ANALYZE, BUFFERS, FORMAT TEXT)
SELECT * FROM sales WHERE sale_date BETWEEN '2023-01-01' AND '2023-03-31';

EXPLAIN (ANALYZE, BUFFERS, FORMAT TEXT)
SELECT * FROM sales WHERE emp_id = 5 AND region = 'North';

-- 3.16 Advanced aggregation with ROLLUP
-- Multi-level aggregation for reporting
SELECT 
    COALESCE(d.dept_name, 'ALL DEPARTMENTS') AS department,
    COALESCE(e.title, 'ALL TITLES') AS title,
    COUNT(e.emp_id) AS emp_count,
    ROUND(AVG(e.salary), 2) AS avg_salary,
    SUM(e.salary) AS total_salary
FROM employees e
JOIN departments d ON e.dept_id = d.dept_id
WHERE e.is_active = TRUE
GROUP BY ROLLUP(d.dept_name, e.title)
ORDER BY d.dept_name NULLS LAST, e.title NULLS LAST;

-- 3.17 UPSERT (INSERT ON CONFLICT)
-- Insert or update a sales target
INSERT INTO sales_targets (emp_id, target_year, target_month, target_amount)
VALUES (1, 2024, 6, 75000.00)
ON CONFLICT (emp_id, target_year, target_month)
DO UPDATE SET target_amount = EXCLUDED.target_amount;

-- 3.18 DELETE with RETURNING and USING
-- Remove cancelled orders and return details
DELETE FROM order_items
WHERE order_id IN (SELECT order_id FROM orders WHERE status = 'cancelled')
RETURNING *;

-- 3.19 Advanced JSONB - nested queries
-- Find products where any dimension exceeds 80
SELECT product_id, product_name, specs->'dimensions' AS dims
FROM products
WHERE (specs->'dimensions'->>'width')::INT > 80
   OR (specs->'dimensions'->>'height')::INT > 80
   OR (specs->'dimensions'->>'depth')::INT > 80;

-- 3.20 Performance analysis query
-- Find duplicate emails (data quality check)
SELECT email, COUNT(*) AS occurrence
FROM employees
GROUP BY email
HAVING COUNT(*) > 1;

-- 3.21 Generate series for calendar tables
SELECT generate_series(
    '2024-01-01'::DATE, 
    '2024-12-31'::DATE, 
    '1 day'::INTERVAL
)::DATE AS calendar_date;

-- 3.22 Percentile calculations with window functions
-- Find salary percentiles within each department
SELECT first_name, last_name, dept_id, salary,
    PERCENT_RANK() OVER (PARTITION BY dept_id ORDER BY salary) AS percentile_rank,
    PERCENTILE_CONT(0.5) WITHIN GROUP (ORDER BY salary) OVER (PARTITION BY dept_id) AS median_salary
FROM employees;

-- 3.23 Gap analysis with window functions
-- Find gaps in employee IDs (simulating missing records)
WITH numbered AS (
    SELECT emp_id, 
        LAG(emp_id) OVER (ORDER BY emp_id) AS prev_id
    FROM employees
)
SELECT emp_id, prev_id, emp_id - prev_id AS gap
FROM numbered
WHERE emp_id - prev_id > 1;

-- 3.24 String aggregation with STRING_AGG
-- List all projects per employee as a comma-separated string
SELECT e.first_name, e.last_name,
    STRING_AGG(p.project_name || ' (' || ep.role || ')', ', ' ORDER BY p.project_name) AS projects
FROM employees e
LEFT JOIN employee_projects ep ON e.emp_id = ep.emp_id
LEFT JOIN projects p ON ep.project_id = p.project_id
GROUP BY e.emp_id, e.first_name, e.last_name
ORDER BY e.last_name;

-- 3.25 Advanced filtering with ALL/ANY
-- Find employees whose salary is greater than ALL employees in HR
SELECT first_name, last_name, salary, dept_id
FROM employees
WHERE salary > ALL (
    SELECT salary FROM employees e2 
    JOIN departments d ON e2.dept_id = d.dept_id 
    WHERE d.dept_name = 'HR'
);
