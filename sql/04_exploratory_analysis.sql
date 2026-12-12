-- =============================================================================
-- 04_exploratory_analysis.sql
-- HR Workforce & Payroll Analysis (Synthetic Dataset)
-- =============================================================================

USE hr_workforce_analytics;

-- Active office location and job grade combinations
SELECT DISTINCT office_location, job_grade
FROM dim_employees
WHERE status = 'Active'
ORDER BY office_location, job_grade;

-- Active employee headcount, gender mix, and workforce share by employment type
SELECT
    employment_type,
    COUNT(*)                                           AS active_headcount,
    SUM(CASE WHEN gender = 'Male'   THEN 1 ELSE 0 END) AS male_cnt,
    SUM(CASE WHEN gender = 'Female' THEN 1 ELSE 0 END) AS female_cnt,
    ROUND(COUNT(*) / SUM(COUNT(*)) OVER () * 100, 1)   AS workforce_share_pct
FROM dim_employees
WHERE status = 'Active'
GROUP BY employment_type
ORDER BY active_headcount DESC;

-- Attendance rates and overtime hours by office location (December 2026)
SELECT
    e.office_location,
    COUNT(DISTINCT e.employee_id)        AS active_headcount,
    ROUND(AVG(a.attendance_rate_pct), 2) AS avg_attendance_pct,
    MIN(a.attendance_rate_pct)           AS min_attendance_pct,
    SUM(a.overtime_hours)                AS total_ot_hours
FROM dim_employees e
JOIN fact_attendance_monthly a ON e.employee_id = a.employee_id
WHERE a.month_date = '2026-12-01'
GROUP BY e.office_location
HAVING active_headcount >= 10
ORDER BY active_headcount DESC;

-- Active employees by contract term type (open-ended permanent vs fixed end date)
SELECT
    CASE WHEN c.end_date IS NULL THEN 'Open-Ended (Permanent)' ELSE 'Fixed End Date' END AS contract_term,
    COUNT(*) AS active_employees
FROM dim_employees e
LEFT JOIN fact_contracts c ON e.employee_id = c.employee_id
WHERE e.status = 'Active'
GROUP BY contract_term;
