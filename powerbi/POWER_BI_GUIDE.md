# Power BI Guide — Project 03 (`hr-workforce-payroll-analytics`)

**Format:** Power BI Project (`powerbi/hr_workforce_payroll.pbip`) using **TMDL** + **PBIR** in free **Power BI Desktop**.

## 1. Portable Data Connection (`DataFolderPath`)
All 6 CSV tables load from `data/processed/` via **`DataFolderPath`** (`expressions.tmdl`). After cloning to a new path, open `hr_workforce_payroll.pbip` → **Home → Transform data → Edit parameters** → update `DataFolderPath` → **Refresh**.

## 2. Avoiding Ambiguous Diamond Paths
- `dim_departments` filters `dim_employees` (`1:*`), and `dim_employees` filters `fact_contracts`, `fact_attendance_monthly`, and `fact_payroll_monthly` (`1:*`).
- `fact_payroll_monthly[dept_id]` does **not** carry a second active relationship to `dim_departments`, preventing Power BI's ambiguous path error while keeping department slicing 100% consistent.
- `dim_date` filters `fact_payroll_monthly[pay_month]` and `fact_attendance_monthly[month_date]` (`1:*`).

## 3. Key DAX Patterns
- **Semi-Additive Monthly Snapshot:** `Paid Headcount (Monthly)`, `Latest Monthly Gross Payroll`, and `Latest Monthly Employer Cost` filter to `MAX(pay_month)` instead of summing across months.
- **`KEEPFILTERS` on Cohort Charts:** `Trainee Cohort Intake` and `Trainee Cohort Active` wrap `trainee_batch <> "Non-Trainee"` inside `KEEPFILTERS(...)` so the visual X-axis retains each individual batch (`Batch 2024-A`..`2026-B`) instead of repeating the grand total.

Full measure list: [`../docs/dax_measures.md`](../docs/dax_measures.md).
