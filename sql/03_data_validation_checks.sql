-- =============================================================================
-- 03_data_validation_checks.sql - HR Workforce & Payroll Analysis
-- =============================================================================

USE hr_workforce_analytics;

-- 1. Row Count Reconciliation
SELECT 'dim_date'                AS table_name, COUNT(*) AS actual_rows,   60 AS expected_rows, IF(COUNT(*) = 60,   'PASS', 'FAIL') AS status FROM dim_date
UNION ALL
SELECT 'dim_departments',                       COUNT(*),                   8,                  IF(COUNT(*) = 8,    'PASS', 'FAIL')           FROM dim_departments
UNION ALL
SELECT 'dim_employees',                         COUNT(*),                 280,                  IF(COUNT(*) = 280,  'PASS', 'FAIL')           FROM dim_employees
UNION ALL
SELECT 'fact_contracts',                        COUNT(*),                 280,                  IF(COUNT(*) = 280,  'PASS', 'FAIL')           FROM fact_contracts
UNION ALL
SELECT 'fact_attendance_monthly',               COUNT(*),                3789,                  IF(COUNT(*) = 3789, 'PASS', 'FAIL')           FROM fact_attendance_monthly
UNION ALL
SELECT 'fact_payroll_monthly',                  COUNT(*),                3789,                  IF(COUNT(*) = 3789, 'PASS', 'FAIL')           FROM fact_payroll_monthly;

-- 2. Payroll Arithmetic & Active Headcount Reconciliation
SELECT
    ROUND(MAX(ABS(gross_pay_rm + illustrative_employer_contrib_rm - total_employer_cost_rm)), 4) AS max_cost_diff,
    ROUND(MAX(ABS(gross_pay_rm - illustrative_employee_deduct_rm - net_pay_rm)), 4)              AS max_net_diff,
    (SELECT COUNT(*) FROM dim_employees WHERE status = 'Active')                                 AS active_emp_dim,
    (SELECT COUNT(*) FROM fact_payroll_monthly WHERE pay_month = '2026-12-01')                   AS paid_emp_dec2026
FROM fact_payroll_monthly;
