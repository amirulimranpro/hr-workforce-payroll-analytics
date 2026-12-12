-- =============================================================================
-- 01_create_schema_and_tables.sql
-- HR Workforce & Payroll Analysis (Synthetic Dataset)
-- Target RDBMS: MySQL 8.0+ / 8.4 LTS
-- =============================================================================

CREATE DATABASE IF NOT EXISTS hr_workforce_analytics
    CHARACTER SET utf8mb4
    COLLATE utf8mb4_0900_ai_ci;

USE hr_workforce_analytics;

DROP TABLE IF EXISTS fact_payroll_monthly;
DROP TABLE IF EXISTS fact_attendance_monthly;
DROP TABLE IF EXISTS fact_contracts;
DROP TABLE IF EXISTS dim_employees;
DROP TABLE IF EXISTS dim_departments;
DROP TABLE IF EXISTS dim_date;

CREATE TABLE dim_date (
    date_key     DATE        NOT NULL,
    year         SMALLINT    NOT NULL,
    quarter      TINYINT     NOT NULL,
    year_quarter CHAR(7)     NOT NULL,
    month_num    TINYINT     NOT NULL,
    month_name   VARCHAR(15) NOT NULL,
    month_short  CHAR(3)     NOT NULL,
    `year_month` CHAR(7)     NOT NULL,
    PRIMARY KEY (date_key),
    INDEX idx_hr_date_ym (year, month_num)
) ENGINE=InnoDB;

CREATE TABLE dim_departments (
    dept_id          VARCHAR(10) NOT NULL,
    dept_name        VARCHAR(60) NOT NULL,
    cost_center      VARCHAR(15) NOT NULL,
    division         VARCHAR(30) NOT NULL,
    office_location  VARCHAR(40) NOT NULL,
    annual_budget_rm INT         NOT NULL,
    PRIMARY KEY (dept_id)
) ENGINE=InnoDB;

CREATE TABLE dim_employees (
    employee_id      VARCHAR(15) NOT NULL,
    employee_name    VARCHAR(80) NOT NULL COMMENT '100% synthetic fictional name',
    gender           VARCHAR(10) NOT NULL,
    state_origin     VARCHAR(30) NOT NULL,
    office_location  VARCHAR(40) NOT NULL,
    dept_id          VARCHAR(10) NOT NULL,
    employment_type  VARCHAR(30) NOT NULL,
    job_grade        VARCHAR(10) NOT NULL,
    trainee_batch    VARCHAR(20) NOT NULL,
    hire_date        DATE        NOT NULL,
    termination_date DATE        NULL,
    status           VARCHAR(25) NOT NULL,
    is_synthetic     TINYINT(1)  NOT NULL DEFAULT 1,
    PRIMARY KEY (employee_id),
    INDEX idx_emp_dept_status (dept_id, status),
    INDEX idx_emp_batch (trainee_batch),
    CONSTRAINT fk_emp_dept FOREIGN KEY (dept_id) REFERENCES dim_departments (dept_id)
) ENGINE=InnoDB;

CREATE TABLE fact_contracts (
    contract_id     VARCHAR(15) NOT NULL,
    employee_id     VARCHAR(15) NOT NULL,
    contract_type   VARCHAR(30) NOT NULL,
    start_date      DATE        NOT NULL,
    end_date        DATE        NULL,
    base_salary_rm  INT         NOT NULL,
    allowance_rm    INT         NOT NULL,
    days_to_expiry  INT         NULL,
    contract_status VARCHAR(30) NOT NULL,
    PRIMARY KEY (contract_id),
    INDEX idx_ctr_status (contract_status),
    CONSTRAINT fk_ctr_emp FOREIGN KEY (employee_id) REFERENCES dim_employees (employee_id),
    CONSTRAINT chk_ctr_sal CHECK (base_salary_rm > 0 AND allowance_rm >= 0)
) ENGINE=InnoDB;

CREATE TABLE fact_attendance_monthly (
    attendance_id       INT          NOT NULL,
    employee_id         VARCHAR(15)  NOT NULL,
    month_date          DATE         NOT NULL,
    working_days        TINYINT      NOT NULL,
    days_present        TINYINT      NOT NULL,
    annual_leave_days   TINYINT      NOT NULL,
    medical_leave_days  TINYINT      NOT NULL,
    unpaid_leave_days   TINYINT      NOT NULL,
    overtime_hours      TINYINT      NOT NULL,
    attendance_rate_pct DECIMAL(5,2) NOT NULL,
    PRIMARY KEY (attendance_id),
    UNIQUE KEY uq_att_emp_month (employee_id, month_date),
    CONSTRAINT fk_att_emp  FOREIGN KEY (employee_id) REFERENCES dim_employees (employee_id),
    CONSTRAINT fk_att_date FOREIGN KEY (month_date)  REFERENCES dim_date (date_key)
) ENGINE=InnoDB;

CREATE TABLE fact_payroll_monthly (
    payroll_id                       INT           NOT NULL,
    employee_id                      VARCHAR(15)   NOT NULL,
    dept_id                          VARCHAR(10)   NOT NULL,
    pay_month                        DATE          NOT NULL,
    base_salary_rm                   DECIMAL(10,2) NOT NULL,
    allowance_rm                     DECIMAL(10,2) NOT NULL,
    overtime_pay_rm                  DECIMAL(10,2) NOT NULL,
    unpaid_leave_deduct_rm           DECIMAL(10,2) NOT NULL,
    gross_pay_rm                     DECIMAL(10,2) NOT NULL,
    illustrative_employer_contrib_rm DECIMAL(10,2) NOT NULL COMMENT 'Simplified NON-STATUTORY 13% estimate',
    illustrative_employee_deduct_rm  DECIMAL(10,2) NOT NULL COMMENT 'Simplified NON-STATUTORY 11% estimate',
    net_pay_rm                       DECIMAL(10,2) NOT NULL,
    total_employer_cost_rm           DECIMAL(10,2) NOT NULL,
    PRIMARY KEY (payroll_id),
    UNIQUE KEY uq_pay_emp_month (employee_id, pay_month),
    INDEX idx_pay_month_dept (pay_month, dept_id),
    CONSTRAINT fk_pay_emp  FOREIGN KEY (employee_id) REFERENCES dim_employees (employee_id),
    CONSTRAINT fk_pay_dept FOREIGN KEY (dept_id)     REFERENCES dim_departments (dept_id),
    CONSTRAINT fk_pay_date FOREIGN KEY (pay_month)   REFERENCES dim_date (date_key)
) ENGINE=InnoDB;
