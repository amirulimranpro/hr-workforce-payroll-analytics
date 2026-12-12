# Data Sources, Synthetic Disclosure & Assumptions — Project 03

**Project:** HR Workforce & Payroll Analytics (`hr-workforce-payroll-analytics`)  
**Generation Date:** 2026-12-12  
**As-Of Reference Date:** `2026-12-01`  
**Generator Script:** `python/01_generate_synthetic_hr_data.py` (`numpy.random.default_rng(42)` — 100% deterministic)  

---

## Mandatory Disclosures
> **1. 100% SYNTHETIC DATA:** Every employee name, ID, salary, contract date, attendance record, and payroll line in this repository is **100% synthetic** and algorithmically generated for portfolio demonstration. Zero confidential employer records or real employee identities were used.
>
> **2. NON-STATUTORY SIMPLIFIED PAYROLL:** Payroll columns `illustrative_employer_contrib_rm` (`13%` of base salary) and `illustrative_employee_deduct_rm` (`11%` of base salary) are **simplified illustrative estimates** created strictly for workforce cost analytics. They are **NOT** legally compliant Malaysian KWSP (EPF), PERKESO (SOCSO), EIS (SIP), or LHDN PCB/MTD statutory payroll calculations.

---

## Generated Relational Tables (`data/raw/` & `data/processed/`)

| File | Grain | Rows | Coverage |
|---|---|---:|---|
| `dim_date.csv` | 1 row per month | `60` | `2024-01-01` to `2028-12-01` |
| `dim_departments.csv` | 1 row per department | `8` | 8 Malaysian corporate departments across KL, Shah Alam, Penang, JB |
| `dim_employees.csv` | 1 row per synthetic employee | `280` | Hires `2024-01-01` to `2026-11-01` (`205` Active, `53` Contract Ended, `22` Resigned) |
| `fact_contracts.csv` | 1 row per employee contract | `280` | Permanent, Fixed-Term (`12–24m`), and 6 Graduate Trainee batches (`Batch 2024-A` to `2026-B`) |
| `fact_attendance_monthly.csv` | 1 row per `(employee_id, month_date)` | `3,762` | 24 monthly cycles (`2025-01-01` to `2026-12-01`) |
| `fact_payroll_monthly.csv` | 1 row per `(employee_id, pay_month)` | `3,762` | 24 monthly payroll runs (`2025-01-01` to `2026-12-01`, RM) |

Full SHA-256 digests are preserved in `data/raw/synthetic_data_manifest.json`.
