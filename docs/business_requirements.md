# Business Requirements Document — HR Workforce & Payroll Analytics

**Project:** `hr-workforce-payroll-analytics` (Portfolio Project 03)  
**Version:** 1.0 | **Date:** 2026-12-12 | **Data Basis:** 100% Synthetic Malaysian Corporate & Graduate Trainee Programme Dataset

---

## 1. Business Background & Problem
A growing Malaysian technology-enabled enterprise running a structured multi-batch Graduate Trainee Programme alongside Permanent and Fixed-Term Contract teams relies on fragmented HR spreadsheets for headcount, monthly payroll cost tracking, and contract renewal monitoring. HR Operations and Finance need a unified relational Star Schema and interactive Power BI monitoring suite to eliminate missed contract renewals, control departmental payroll budgets, and track cohort retention.

## 2. Stakeholders
- **Head of Human Resources / HRBP:** Monitors active headcount, graduate trainee batch progression, attendance, and voluntary vs. contract-end attrition.
- **HR Operations & Talent Lead:** Tracks fixed-term and trainee contracts expiring within `≤30 days` and `31–90 days` to execute timely renewals or permanent conversions.
- **Finance / FP&A Controller:** Tracks monthly payroll run-rate, total illustrative employer cost vs. departmental annual budget, and overtime expenditure.

## 3. Business Questions
1. What is the current employee headcount?
2. What is the monthly payroll expenditure?
3. Which employee contracts are approaching expiration?
4. Which departments have the highest workforce costs?
5. What are the employee turnover and recruitment trends?
6. How does workforce distribution vary across batches and departments?

## 4. KPI Definitions & Guardrails

| KPI | Formula / Rule | Format | Guardrail |
|---|---|---|---|
| **Active Headcount** | `COUNT(dim_employees WHERE status = 'Active')` | `#,##0` | `205` as of `2026-12-01`; NEVER sum monthly payroll headcounts across months! |
| **Latest Monthly Gross Payroll** | `SUM(gross_pay_rm)` at `MAX(pay_month)` | `"RM "#,##0` | `RM 1,438,725` (Dec 2026) |
| **Latest Monthly Employer Cost** | `SUM(total_employer_cost_rm)` at `MAX(pay_month)` | `"RM "#,##0` | `RM 1,608,622` (Dec 2026, simplified illustrative non-statutory) |
| **FY2026 Total Employer Cost** | `SUM(total_employer_cost_rm)` for `year = 2026` | `"RM "#,##0` | `RM 17,862,872` vs total dept budgets `RM 20,050,000` (`89.1%` utilization) |
| **Contracts Expiring ≤30d / ≤90d** | `COUNT(fact_contracts)` by `contract_status` | `#,##0` | `10` urgent (`≤30d`), `31` total (`≤90d`) |
| **Annual Turnover Rate (2026)** | `Exits(2026) / Avg Monthly Headcount(2026)` | `0.0%` | `45 / 188.8 = 23.8%` (distinguishes voluntary resignations vs. scheduled contract completions) |
| **Avg Monthly Attendance Rate** | `AVERAGE(fact_attendance_monthly[attendance_rate_pct])` | `0.0%` | `96.1%` (Dec 2026) |

## 5. Limitations & Compliance Disclaimer
- Synthetic dataset designed to showcase relational HR/payroll data modelling; simplified `13%` / `11%` contribution estimates are **not** legally compliant Malaysian EPF/SOCSO/EIS/PCB statutory calculations.
