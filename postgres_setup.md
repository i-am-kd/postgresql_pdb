1. check if it is running 
- `sudo systemctl status postgresql`
if not running: `sudo systemctl start postgresql`

2. check database 
- `psql -d postgres` - postgres is default database 
- `psql -U kd -d postgres` - kd is user 

3. create database 
- `CREATE DATABASE practice_pdb;`

4. check created and existing database 
- from inside postgres - `psql -d postgres \l`

5. connect to vscode 

6. understand the database 
- 1. database tables  from inside database
    - `\dt ` 