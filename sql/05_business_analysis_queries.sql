-- =============================================================================
-- 05_business_analysis_queries.sql
-- HR Workforce & Payroll Analysis (Synthetic Dataset)
-- Purpose: Business analysis queries covering headcount, payroll, budgets, and contracts.
-- =============================================================================

USE hr_workforce_analytics;

-- -----------------------------------------------------------------------------
-- BQ1: Current Employee Headcount Breakdown (As-Of 2026-12-01)
-- -----------------------------------------------------------------------------
SELECT
    status,
    COUNT(*)                                              AS headcount,
    SUM(CASE WHEN employment_type = 'Permanent'           THEN 1 ELSE 0 END) AS permanent_cnt,
    SUM(CASE WHEN employment_type = 'Fixed-Term Contract' THEN 1 ELSE 0 END) AS contract_cnt,
    SUM(CASE WHEN employment_type = 'Graduate Trainee'    THEN 1 ELSE 0 END) AS trainee_cnt
FROM dim_employees
GROUP BY status
ORDER BY headcount DESC;

-- -----------------------------------------------------------------------------
-- BQ2: Monthly Payroll Expenditure Trend with MoM & YoY Growth (LAG)
-- -----------------------------------------------------------------------------
WITH monthly_pay AS (
    SELECT
        p.pay_month,
        d.`year_month`,
        COUNT(DISTINCT p.employee_id)          AS paid_headcount,
        SUM(p.gross_pay_rm)                    AS gross_payroll_rm,
        SUM(p.overtime_pay_rm)                 AS overtime_rm,
        SUM(p.illustrative_employer_contrib_rm) AS employer_contrib_est_rm,
        SUM(p.total_employer_cost_rm)          AS total_employer_cost_rm
    FROM fact_payroll_monthly p
    JOIN dim_date d ON p.pay_month = d.date_key
    GROUP BY p.pay_month, d.`year_month`
)
SELECT
    `year_month`,
    paid_headcount,
    ROUND(gross_payroll_rm, 2)                                                  AS gross_payroll_rm,
    ROUND(total_employer_cost_rm, 2)                                            AS total_employer_cost_rm,
    ROUND(total_employer_cost_rm / paid_headcount, 2)                           AS avg_cost_per_employee_rm,
    ROUND((total_employer_cost_rm - LAG(total_employer_cost_rm, 1) OVER (ORDER BY pay_month))
          / LAG(total_employer_cost_rm, 1) OVER (ORDER BY pay_month) * 100, 2)  AS mom_cost_pct,
    ROUND((total_employer_cost_rm - LAG(total_employer_cost_rm, 12) OVER (ORDER BY pay_month))
          / LAG(total_employer_cost_rm, 12) OVER (ORDER BY pay_month) * 100, 2) AS yoy_cost_pct
FROM monthly_pay
ORDER BY pay_month DESC
LIMIT 12;

-- -----------------------------------------------------------------------------
-- BQ3: Which Employee Contracts Are Approaching Expiration (<= 90 Days)?
-- -----------------------------------------------------------------------------
SELECT
    c.contract_status,
    c.days_to_expiry,
    e.employee_id,
    e.employee_name,
    d.dept_name,
    e.employment_type,
    e.trainee_batch,
    c.end_date,
    c.base_salary_rm,
    CASE
        WHEN c.days_to_expiry <= 30 THEN 'URGENT: Action This Month'
        ELSE 'UPCOMING: Plan Renewal / Conversion'
    END AS hr_action_priority
FROM fact_contracts c
JOIN dim_employees e   ON c.employee_id = e.employee_id
JOIN dim_departments d ON e.dept_id     = d.dept_id
WHERE c.contract_status IN ('Expiring <=30 Days', 'Expiring 31-90 Days')
ORDER BY c.days_to_expiry ASC, d.dept_name;

-- -----------------------------------------------------------------------------
-- BQ4: Which Departments Have the Highest Workforce Costs? (FY2026 vs Budget)
-- -----------------------------------------------------------------------------
WITH fy26_dept AS (
    SELECT
        p.dept_id,
        SUM(p.gross_pay_rm)            AS fy26_gross_rm,
        SUM(p.total_employer_cost_rm)  AS fy26_total_cost_rm,
        SUM(CASE WHEN p.pay_month = '2026-12-01' THEN p.total_employer_cost_rm ELSE 0 END) AS dec26_cost_rm,
        COUNT(DISTINCT CASE WHEN p.pay_month = '2026-12-01' THEN p.employee_id END)        AS dec26_headcount
    FROM fact_payroll_monthly p
    WHERE YEAR(p.pay_month) = 2026
    GROUP BY p.dept_id
)
SELECT
    ROW_NUMBER() OVER (ORDER BY f.fy26_total_cost_rm DESC)                      AS row_num,
    RANK() OVER (ORDER BY f.fy26_total_cost_rm DESC)                            AS cost_rank,
    DENSE_RANK() OVER (ORDER BY f.fy26_total_cost_rm DESC)                      AS cost_dense_rank,
    d.dept_name,
    d.division,
    f.dec26_headcount,
    ROUND(f.dec26_cost_rm, 2)                                                   AS dec26_employer_cost_rm,
    ROUND(f.fy26_total_cost_rm, 2)                                              AS fy26_employer_cost_rm,
    d.annual_budget_rm,
    ROUND(f.fy26_total_cost_rm / d.annual_budget_rm * 100, 1)                   AS budget_utilization_pct,
    ROUND(f.dec26_cost_rm / f.dec26_headcount, 2)                               AS avg_monthly_cost_per_head_rm
FROM fy26_dept f
JOIN dim_departments d ON f.dept_id = d.dept_id
ORDER BY cost_rank;

-- -----------------------------------------------------------------------------
-- BQ5: Employee Recruitment & Turnover Trends by Quarter (2025–2026)
-- -----------------------------------------------------------------------------
WITH hires AS (
    SELECT DATE_FORMAT(hire_date, '%Y') AS yr, QUARTER(hire_date) AS qtr, COUNT(*) AS hires_cnt
    FROM dim_employees
    WHERE hire_date >= '2025-01-01'
    GROUP BY yr, qtr
),
exits AS (
    SELECT
        DATE_FORMAT(termination_date, '%Y') AS yr,
        QUARTER(termination_date) AS qtr,
        COUNT(*) AS total_exits,
        SUM(CASE WHEN status = 'Resigned' THEN 1 ELSE 0 END) AS voluntary_resignations,
        SUM(CASE WHEN status = 'Contract Ended' THEN 1 ELSE 0 END) AS contract_completions
    FROM dim_employees
    WHERE termination_date >= '2025-01-01'
    GROUP BY yr, qtr
)
SELECT
    CONCAT(h.yr, '-Q', h.qtr)                AS year_quarter,
    h.hires_cnt,
    COALESCE(x.total_exits, 0)               AS total_exits,
    COALESCE(x.voluntary_resignations, 0)    AS voluntary_resignations,
    COALESCE(x.contract_completions, 0)      AS contract_completions,
    (h.hires_cnt - COALESCE(x.total_exits, 0)) AS net_headcount_change
FROM hires h
LEFT JOIN exits x ON h.yr = x.yr AND h.qtr = x.qtr
ORDER BY year_quarter;

-- -----------------------------------------------------------------------------
-- BQ6: Workforce Distribution Across Graduate Trainee Batches & Departments
-- -----------------------------------------------------------------------------
SELECT
    e.trainee_batch,
    COUNT(*)                                                                AS total_intake,
    SUM(CASE WHEN e.status = 'Active'         THEN 1 ELSE 0 END)            AS active_now,
    SUM(CASE WHEN e.status = 'Contract Ended' THEN 1 ELSE 0 END)            AS completed_contract,
    SUM(CASE WHEN e.status = 'Resigned'       THEN 1 ELSE 0 END)            AS resigned_early,
    ROUND(SUM(CASE WHEN e.status = 'Active' THEN 1 ELSE 0 END) / COUNT(*) * 100, 1) AS active_retention_pct
FROM dim_employees e
WHERE e.trainee_batch <> 'Non-Trainee'
GROUP BY e.trainee_batch
ORDER BY e.trainee_batch;
