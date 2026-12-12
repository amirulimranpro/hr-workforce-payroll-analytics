# Data Dictionary — HR Workforce & Payroll Analytics

All tables are **100% synthetic** (`seed=42`, As-Of `2026-12-01`, currency: Malaysian Ringgit `RM`).

- **`dim_date.csv` (60 rows):** Monthly calendar (`2024-01-01` to `2028-12-01`): `date_key` (PK), `year`, `quarter`, `year_quarter`, `month_num`, `month_name`, `month_short`, `year_month`.
- **`dim_departments.csv` (8 rows):** `dept_id` (PK), `dept_name`, `cost_center`, `division`, `office_location`, `annual_budget_rm`.
- **`dim_employees.csv` (280 rows):** `employee_id` (PK), `employee_name` (synthetic), `gender`, `state_origin`, `office_location`, `dept_id` (FK), `employment_type` (`Permanent`, `Fixed-Term Contract`, `Graduate Trainee`), `job_grade` (`GT-1`, `E1`, `E2`, `S1`, `M1`, `M2`), `trainee_batch` (`Batch 2024-A`..`2026-B` or `Non-Trainee`), `hire_date`, `termination_date` (nullable), `status` (`Active`, `Resigned`, `Contract Ended`), `is_synthetic` (`1`).
- **`fact_contracts.csv` (280 rows):** `contract_id` (PK), `employee_id` (FK), `contract_type`, `start_date`, `end_date` (nullable for Permanent), `base_salary_rm`, `allowance_rm`, `days_to_expiry` (nullable), `contract_status` (`Active (Permanent)`, `Active (Fixed/Trainee)`, `Expiring <=30 Days`, `Expiring 31-90 Days`, `Completed`, `Terminated Early`).
- **`fact_attendance_monthly.csv` (3,762 rows):** `attendance_id` (PK), `employee_id` (FK), `month_date` (FK→`dim_date`), `working_days`, `days_present`, `annual_leave_days`, `medical_leave_days`, `unpaid_leave_days`, `overtime_hours`, `attendance_rate_pct`.
- **`fact_payroll_monthly.csv` (3,762 rows):** `payroll_id` (PK), `employee_id` (FK), `dept_id` (FK), `pay_month` (FK→`dim_date`), `base_salary_rm`, `allowance_rm`, `overtime_pay_rm`, `unpaid_leave_deduct_rm`, `gross_pay_rm`, `illustrative_employer_contrib_rm` *(non-statutory 13% estimate)*, `illustrative_employee_deduct_rm` *(non-statutory 11% estimate)*, `net_pay_rm`, `total_employer_cost_rm`.
