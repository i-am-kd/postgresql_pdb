-- all columns for all tables 
SELECT table_name, column_name, data_type, is_nullable
FROM information_schema.columns
WHERE table_schema = 'public'
ORDER BY table_name, ordinal_position;


-- 2. quick review of each table 
SELECT * FROM departments LIMIT 3;
SELECT * FROM employee_projects LIMIT 3;
SELECT * FROM employees LIMIT 3;
SELECT * FROM sales LIMIT 3;
SELECT * FROM order_items LIMIT 3;
SELECT * FROM orders LIMIT 3;   
SELECT * FROM products LIMIT 3;
SELECT * FROM sales_targets LIMIT 3;
SELECT * FROM categories LIMIT 3;
SELECT * FROM projects LIMIT 3;

-- 3. count records in each table 
SELECT 'departments' AS table_name, COUNT(*) as row_count FROM departments
UNION ALL
SELECT 'employees', COUNT(*) FROM employees
UNION ALL
SELECT 'employee_projects', COUNT(*) FROM employee_projects
UNION ALL
SELECT 'projects', COUNT(*) FROM projects
UNION ALL
SELECT 'products', COUNT(*) FROM products
ORDER BY table_name;