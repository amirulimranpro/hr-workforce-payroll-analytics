-- =============================================================================
-- 02_load_data.sql - HR Workforce & Payroll Analysis
-- Run from repository root:
--   cd hr-workforce-payroll-analytics
--   mysql --local-infile=1 -u root -p < sql/02_load_data.sql
-- =============================================================================

USE hr_workforce_analytics;

LOAD DATA LOCAL INFILE 'data/processed/dim_date.csv'
INTO TABLE dim_date
FIELDS TERMINATED BY ',' OPTIONALLY ENCLOSED BY '"'
LINES TERMINATED BY '\n'
IGNORE 1 LINES
(date_key, year, quarter, year_quarter, month_num, month_name, month_short, `year_month`);

LOAD DATA LOCAL INFILE 'data/processed/dim_departments.csv'
INTO TABLE dim_departments
FIELDS TERMINATED BY ',' OPTIONALLY ENCLOSED BY '"'
LINES TERMINATED BY '\n'
IGNORE 1 LINES
(dept_id, dept_name, cost_center, division, office_location, annual_budget_rm);

LOAD DATA LOCAL INFILE 'data/processed/dim_employees.csv'
INTO TABLE dim_employees
FIELDS TERMINATED BY ',' OPTIONALLY ENCLOSED BY '"'
LINES TERMINATED BY '\n'
IGNORE 1 LINES
(employee_id, employee_name, gender, state_origin, office_location, dept_id, employment_type, job_grade, trainee_batch, hire_date, @term_dt, status, is_synthetic)
SET termination_date = NULLIF(@term_dt, '');

LOAD DATA LOCAL INFILE 'data/processed/fact_contracts.csv'
INTO TABLE fact_contracts
FIELDS TERMINATED BY ',' OPTIONALLY ENCLOSED BY '"'
LINES TERMINATED BY '\n'
IGNORE 1 LINES
(contract_id, employee_id, contract_type, start_date, @end_dt, base_salary_rm, allowance_rm, @dte, contract_status)
SET
    end_date       = NULLIF(@end_dt, ''),
    days_to_expiry = NULLIF(@dte, '');

LOAD DATA LOCAL INFILE 'data/processed/fact_attendance_monthly.csv'
INTO TABLE fact_attendance_monthly
FIELDS TERMINATED BY ',' OPTIONALLY ENCLOSED BY '"'
LINES TERMINATED BY '\n'
IGNORE 1 LINES
(attendance_id, employee_id, month_date, working_days, days_present, annual_leave_days, medical_leave_days, unpaid_leave_days, overtime_hours, attendance_rate_pct);

LOAD DATA LOCAL INFILE 'data/processed/fact_payroll_monthly.csv'
INTO TABLE fact_payroll_monthly
FIELDS TERMINATED BY ',' OPTIONALLY ENCLOSED BY '"'
LINES TERMINATED BY '\n'
IGNORE 1 LINES
(payroll_id, employee_id, dept_id, pay_month, base_salary_rm, allowance_rm, overtime_pay_rm, unpaid_leave_deduct_rm, gross_pay_rm, illustrative_employer_contrib_rm, illustrative_employee_deduct_rm, net_pay_rm, total_employer_cost_rm);
