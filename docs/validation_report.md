# Quality Assurance & Validation Report — HR Workforce & Payroll Analysis

**Verification Statuses:** **`PASS`** | **`FAIL`** | **`NOT TESTED`** (untested checks are never marked as passed).

---

| Check ID | Domain | Verification Check | Status | Evidence |
|---|---|---|---|---|
| **QA-01** | Synthetic Data Generation | Deterministic synthetic generation (`seed=42`), `is_synthetic=1` flag & non-statutory payroll disclosure | **PASS** | `dim_date=60`, `dim_departments=8`, `dim_employees=280`, `fact_contracts=280`, `fact_attendance_monthly=3,789`, `fact_payroll_monthly=3,789` |
| **QA-02** | Domain Integrity | Zero negative `days_to_expiry` values on active contracts; retained alumni cohort tags intact | **PASS** | Verified `24` expiring `<=90` days (`30–89` days remaining as of `2026-12-01`) |
| **QA-03** | Excel Build | 8-sheet `.xlsx` OOXML creation & formula QA structure | **PASS** | `excel/hr_workforce_payroll_qa.xlsx` validated |
| **QA-04** | Excel Runtime & PivotTable | Open workbook in Microsoft Excel, run `Ctrl+Alt+F9`, verify `DQ-01`–`DQ-05` `PASS`, and build Cohort Status PivotTable | **PASS** | Verified in Excel screenshots (`01_data_quality_checks.jpg`, `02_pivottable_cohort_status.jpg`): `DQ-01`–`DQ-05` `PASS`; PivotTable reconciles `208` Active / `280` Total |
| **QA-05** | MySQL 8 Execution | Run `sql/01`–`05` from repo root against MySQL `8.4.9` | **PASS** | `6/6` table counts matched; `0.00` payroll diff; `208` active staff = `208` Dec 2026 payroll records |
| **QA-06** | Power BI Model & Report | Unambiguous 7-table Star/Snowflake model, `DataFolderPath` parameter, `19` DAX measures, 3 PBIR pages | **PASS** | Distinct per-cohort batch bars (`8/4`, `10/5`, `12/9`, `9/4`, `13/12`, `6/6`) and KPIs verified in `screenshots/powerbi/` |
