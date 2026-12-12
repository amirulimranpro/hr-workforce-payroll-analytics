# Data Quality Report & Cleaning Log — Project 03

**Dataset Basis:** 100% Synthetic Malaysian HR & Payroll Dataset (`python/01_generate_synthetic_hr_data.py`, seed `42`, As-Of `2026-12-01`)

## Integrity Audit Summary
| Check | Result | Evidence |
|---|---|---|
| Primary Key Uniqueness (`dim_departments`, `dim_employees`, `fact_contracts`, `fact_attendance_monthly`, `fact_payroll_monthly`) | **PASS** | `0` duplicate PKs across all 6 tables (`8`, `280`, `280`, `3,762`, `3,762`, `60`) |
| Foreign Key Referential Integrity | **PASS** | `0` orphan `employee_id`, `dept_id`, or `pay_month`/`month_date` records |
| Payroll-to-Attendance 1:1 Alignment | **PASS** | Exact `3,762` monthly attendance rows match `3,762` monthly payroll rows (`1:1` per active employee-month) |
| Payroll Arithmetic Identity | **PASS** | `gross_pay = base - unpaid_leave_deduct + allowance + overtime`, `net_pay = gross - employee_deduct_est`, `total_cost = gross + employer_contrib_est` (`0.00` variance) |
| Active Headcount Reconciliation | **PASS** | `208` `Active` employees in `dim_employees` matches exactly `208` paid employees in `2026-12-01` payroll |
| Synthetic & Non-Statutory Labelling | **PASS** | `is_synthetic = 1` column on `dim_employees`; `illustrative_*` naming on simplified non-statutory payroll estimates |

## Employee-Level Payroll Outlier & Budget Reconciliation
- **Highest Monthly Gross Pay (`RM 21,000.00`):** `EMP-0184` (*Irfan Salleh*, Grade `M2`, Software Engineering, e.g., `2026-01` to `2026-03`) — `RM 20,600` base salary + `RM 400` allowance + `RM 0` overtime. Verified valid senior-manager compensation.
- **Lowest Monthly Gross Pay (`RM 2,580.95`):** `EMP-0096` (*Zhi Ming Lim*, Grade `GT-1`, Operations & Supply Chain, `2026-09`) — `RM 2,500` trainee base + `RM 200` allowance minus `RM 119.05` (1 day unpaid leave deduction `2,500 / 21`). Verified valid arithmetic.
- **Departmental FY2026 Budget Overrun (`114.8%`):** **Software Engineering (`D02`)** accrued `RM 4,820,300.87` total FY2026 illustrative employer cost against an `RM 4,200,000` annual budget (`52` active staff in Dec 2026). All 7 remaining departments finished under budget (`68.1%` to `97.3%`).
