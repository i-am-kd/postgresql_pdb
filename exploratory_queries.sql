-- Relationship 
-- department (1) - (many) employees
-- department(1) - (many) projects (via dept_names)
-- employees(many) - (many) projects (via employee_project)
-- categories(1) - (many)products
-- products(1) -( many)order_items
-- orders(1) - (many)order_items
-- employees(1) - (many) sales
-- employees(1) - (many)sales_targes

--1. department overview 
-- se all departments with their budgets and locations 
SELECT * FROM departments ORDER BY budget DESC ;

-- how many employees in each department (including counts )
SELECT d.dept_name, d.location, d.budget, 
    COUNT(e.emp_id)  AS employee_count
FROM departments d
LEFT JOIN employees e ON d.dept_id=e.dept_id
GROUP BY d.dept_id, d.dept_name, d.location, d.budget
ORDER BY employee_count DESC;


-- 2. Employee Analysis
-- top 10 hghest paid employees with their department 
SELECT e.first_name || ''|| e.last_name as full_name,
    e.title, e.salary, d.dept_name, 
    EXTRACT(YEAR FROM AGE(CURRENT_DATE, e.hire_date)) AS years_employed
FROM employees e 
JOIN departments d ON e.dept_id = d.dept_id
WHERE e.is_active = TRUE
ORDER BY e.salary DESC
LIMIT 10;

-- salary statistics by department 
SELECT d.dept_name, COUNT(*) AS employee_count,
ROUND(AVG(e.salary), 2) AS avg_salary,
MIN(e.salary) AS min_salary,
MAX(e.salary) AS max_salary,
ROUND(STDDEV(e.salary), 2) AS salary_std_dev
FROM employees e
JOIN departments d ON e.dept_id = d.dept_id
WHERE e.is_active= TRUE
GROUP BY d.dept_name
ORDER BY avg_salary DESC;

