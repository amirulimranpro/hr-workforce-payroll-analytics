# DAX Measures Specification — HR Workforce & Payroll Analytics

**Disclaimer:** 100% synthetic Malaysian workforce dataset (`seed=42`, As-Of `2026-12-01`); simplified non-statutory payroll estimates.  
**Measure Table:** `_Measures` (`19` measures across 3 Display Folders — 100% reconciled with `_Measures.tmdl` and `analytics_validation_results.json`).

---

## Folder 1: `01. Workforce` (8 Measures)

| Measure | DAX Expression | Format | Verified Value (Dec 2026) |
|---|---|---|---|
| `Active Headcount` | `CALCULATE(COUNTROWS(dim_employees), dim_employees[status] = "Active")` | `#,##0` | `208` |
| `Active Graduate Trainees` | `CALCULATE([Active Headcount], dim_employees[employment_type] = "Graduate Trainee")` | `#,##0` | `31` |
| `Permanent Headcount` | `CALCULATE([Active Headcount], dim_employees[employment_type] = "Permanent")` | `#,##0` | `149` |
| `Fixed-Term Headcount` | `CALCULATE([Active Headcount], dim_employees[employment_type] = "Fixed-Term Contract")` | `#,##0` | `28` |
| `Paid Headcount (Monthly)` | `VAR LatestM = MAX(fact_payroll_monthly[pay_month]) RETURN IF(NOT ISBLANK(LatestM), CALCULATE(DISTINCTCOUNT(fact_payroll_monthly[employee_id]), fact_payroll_monthly[pay_month] = LatestM))` | `#,##0` | `208` |
| `Annual Turnover 2026 (%)` | `VAR Exits26 = CALCULATE(COUNTROWS(dim_employees), YEAR(dim_employees[termination_date]) = 2026) VAR AvgHC = AVERAGEX(CALCULATETABLE(VALUES(fact_payroll_monthly[pay_month]), YEAR(fact_payroll_monthly[pay_month]) = 2026), CALCULATE(DISTINCTCOUNT(fact_payroll_monthly[employee_id]))) RETURN DIVIDE(Exits26, AvgHC)` | `0.0%` | `22.0%` (`21.98%`) |
| `Trainee Cohort Intake` | `CALCULATE(COUNTROWS(dim_employees), KEEPFILTERS(dim_employees[trainee_batch] <> "Non-Trainee"))` | `#,##0` | `58` total trainees |
| `Trainee Cohort Active` | `CALCULATE(COUNTROWS(dim_employees), KEEPFILTERS(dim_employees[trainee_batch] <> "Non-Trainee"), dim_employees[status] = "Active")` | `#,##0` | `40` active/alumni |

---

## Folder 2: `02. Payroll & Cost` (6 Measures)

| Measure | DAX Expression | Format | Verified Value |
|---|---|---|---|
| `Latest Monthly Gross Payroll` | `VAR LatestM = MAX(fact_payroll_monthly[pay_month]) RETURN IF(NOT ISBLANK(LatestM), CALCULATE(SUM(fact_payroll_monthly[gross_pay_rm]), fact_payroll_monthly[pay_month] = LatestM))` | `"RM "#,##0` | `RM 1,456,317` (Dec 2026) |
| `Latest Monthly Employer Cost` | `VAR LatestM = MAX(fact_payroll_monthly[pay_month]) RETURN IF(NOT ISBLANK(LatestM), CALCULATE(SUM(fact_payroll_monthly[total_employer_cost_rm]), fact_payroll_monthly[pay_month] = LatestM))` | `"RM "#,##0` | `RM 1,628,216` (Dec 2026) |
| `FY2026 Employer Cost (RM)` | `CALCULATE(SUM(fact_payroll_monthly[total_employer_cost_rm]), dim_date[year] = 2026)` | `"RM "#,##0` | `RM 18,060,836` |
| `Dept Annual Budget (RM)` | `SUM(dim_departments[annual_budget_rm])` | `"RM "#,##0` | `RM 20,050,000` |
| `Budget Utilization (%)` | `DIVIDE([FY2026 Employer Cost (RM)], [Dept Annual Budget (RM)])` | `0.0%` | `90.1%` (D02 `114.8%`) |
| `Avg Cost per Employee` | `DIVIDE([Latest Monthly Employer Cost], [Paid Headcount (Monthly)])` | `"RM "#,##0` | `RM 7,828` (Dec 2026) |

---

## Folder 3: `03. Contracts & Attendance` (5 Measures)

| Measure | DAX Expression | Format | Verified Value (As-Of `2026-12-01`) |
|---|---|---|---|
| `Contract Count` | `COUNTROWS(fact_contracts)` | `#,##0` | `280` |
| `Contracts Expiring <=30d` | `CALCULATE(COUNTROWS(fact_contracts), fact_contracts[contract_status] = "Expiring <=30 Days")` | `#,##0` | `1` |
| `Contracts Expiring <=90d` | `CALCULATE(COUNTROWS(fact_contracts), fact_contracts[contract_status] IN {"Expiring <=30 Days", "Expiring 31-90 Days"})` | `#,##0` | `24` |
| `Days to Expiry (Expiring <=90d)` | `CALCULATE(MIN(fact_contracts[days_to_expiry]), fact_contracts[contract_status] IN {"Expiring <=30 Days", "Expiring 31-90 Days"})` | `0" days"` | `30` to `89 days` |
| `Avg Attendance Rate (%)` | `VAR LatestM = MAX(fact_attendance_monthly[month_date]) RETURN IF(NOT ISBLANK(LatestM), CALCULATE(AVERAGE(fact_attendance_monthly[attendance_rate_pct]), fact_attendance_monthly[month_date] = LatestM) / 100)` | `0.0%` | `96.5%` (`96.49%`) |
