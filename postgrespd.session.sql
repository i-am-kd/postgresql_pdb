-- + understadning the database tables

SELECT table_name
FROM information_schema.tables
WHERE table_schema ='public';

--+ understadning columns of each tables 
SELECT column_name, data_type, is_nullable, character_maximum_length
FROM information_schema.columns
WHERE table_name = 'employees';

SELECT column_name, data_type, is_nullable, character_maximum_length
FROM information_schema.columns
WHERE table_name = 'departments';


--+ sample data from each table 
SELECT * FROM employees LIMIT 5;
SELECT * FROM departments LIMIT 5;
SELECT * FROM employee_projects LIMIT 3;
SELECT * FROM projects LIMIT 3;


-- Basic Data summary 
SELECT COUNT(*) AS total_employees FROM employees;

-- count active employee vs inactive employees
SELECT COUNT(*) as active_employee
FROM employees 
GROUP BY is_active;

-- count employees per department 
SELECT d.dept_name, COUNT(*) AS employee_count 
FROM employees e 
JOIN departments d ON e.dept_id = d.dept_id
GROUP BY d.dept_name
ORDER BY employee_count DESC;

--Data range 
-- salary range 
SELECT MIN(salary) AS min_salary,
    AVG(salary)::numeric(10,2) AS average_salary, MAX(salary) AS max_salary
FROM employees;

-- unique job title 
SELECT DISTINCT title FROM employees ORDER BY title;