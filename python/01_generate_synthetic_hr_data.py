"""
01_generate_synthetic_hr_data.py
Generates a 100% SYNTHETIC Malaysian HR, Graduate Trainee Programme & Simplified Payroll
relational dataset (seed=42) into data/raw/ and validated Star Schema copies in data/processed/.

IMPORTANT DISCLOSURES:
  1. 100% SYNTHETIC DATA: All employee names, IDs, contracts, attendance, and salaries are
     fictional and algorithmically generated for portfolio demonstration. No confidential
     employer records or real employee identities are used.
  2. NON-STATUTORY PAYROLL: Simplified illustrative employer contribution (13%) and employee
     deduction (11%) formulas are used strictly for BI cost modelling and do NOT represent
     legally compliant Malaysian EPF (KWSP), SOCSO (PERKESO), EIS, or LHDN PCB statutory tables.
"""

from __future__ import annotations

import hashlib
import json
from datetime import date, datetime, timezone
from pathlib import Path
import numpy as np
import pandas as pd

PROJECT_ROOT = Path(__file__).resolve().parent.parent
RAW_DIR = PROJECT_ROOT / "data" / "raw"
PROC_DIR = PROJECT_ROOT / "data" / "processed"
RAW_DIR.mkdir(parents=True, exist_ok=True)
PROC_DIR.mkdir(parents=True, exist_ok=True)

AS_OF_DATE = pd.Timestamp("2026-12-01")
RNG = np.random.default_rng(42)

FIRST_NAMES_M = [
    "Aiman", "Danish", "Faris", "Hakim", "Irfan", "Luqman", "Nabil", "Syafiq", "Zul", "Haziq",
    "Wei Jie", "Jun Hao", "Kah Wai", "Zhi Ming", "Boon Kiat", "Darren", "Kelvin", "Ryan",
    "Arvind", "Praveen", "Dinesh", "Vikram", "Suresh", "Samuel", "Jason", "Adrian",
]
FIRST_NAMES_F = [
    "Aina", "Balqis", "Farah", "Hana", "Izzati", "Nadia", "Nurul", "Siti", "Syirah", "Yasmin",
    "Mei Ling", "Siew Ping", "Jia Wen", "Xin Yi", "Pei Shan", "Chloe", "Rachel", "Michelle",
    "Kavitha", "Priya", "Shalini", "Divya", "Anitha", "Esther", "Grace", "Sarah",
]
LAST_NAMES = [
    "Abdullah", "Aziz", "Hassan", "Ibrahim", "Ismail", "Rahman", "Razak", "Salleh", "Yusof", "Zainal",
    "Tan", "Lim", "Lee", "Wong", "Ng", "Chong", "Goh", "Ooi", "Teoh", "Liew",
    "Subramaniam", "Nair", "Pillai", "Krishnan", "Ramasamy", "Bujang", "Lajim", "Kitingan",
]

DEPARTMENTS = [
    ("D01", "Data & Analytics", "CC-101", "Technology", "Kuala Lumpur", 2600000),
    ("D02", "Software Engineering", "CC-102", "Technology", "Kuala Lumpur", 4200000),
    ("D03", "IT Infrastructure & Ops", "CC-103", "Technology", "Shah Alam", 2300000),
    ("D04", "Finance & Accounts", "CC-201", "Corporate", "Kuala Lumpur", 1900000),
    ("D05", "Human Resources", "CC-202", "Corporate", "Kuala Lumpur", 1450000),
    ("D06", "Commercial & Sales", "CC-301", "Commercial", "Shah Alam", 3100000),
    ("D07", "Operations & Supply Chain", "CC-302", "Operations", "Pulau Pinang", 2900000),
    ("D08", "Risk & Compliance", "CC-203", "Corporate", "Johor Bahru", 1600000),
]

MALAYSIAN_STATES = [
    "Selangor", "W.P. Kuala Lumpur", "Johor", "Pulau Pinang", "Perak",
    "Sarawak", "Sabah", "Negeri Sembilan", "Melaka", "Kedah", "Pahang", "Kelantan", "Terengganu",
]

BATCH_SCHEDULES = {
    "Batch 2024-A": pd.Timestamp("2024-02-01"),
    "Batch 2024-B": pd.Timestamp("2024-08-01"),
    "Batch 2025-A": pd.Timestamp("2025-02-01"),
    "Batch 2025-B": pd.Timestamp("2025-08-01"),
    "Batch 2026-A": pd.Timestamp("2026-02-01"),
    "Batch 2026-B": pd.Timestamp("2026-08-01"),
}


def sha256_file(p: Path) -> str:
    return hashlib.sha256(p.read_bytes()).hexdigest()


def main() -> None:
    dim_dept = pd.DataFrame(
        DEPARTMENTS,
        columns=["dept_id", "dept_name", "cost_center", "division", "office_location", "annual_budget_rm"],
    )
    dept_ids = dim_dept["dept_id"].tolist()
    dept_weights = [0.13, 0.20, 0.11, 0.10, 0.08, 0.15, 0.15, 0.08]
    dept_loc = dict(zip(dim_dept["dept_id"], dim_dept["office_location"]))

    # 1. Generate 280 synthetic employees (Permanent, Fixed-Term Contract, Graduate Trainee)
    employees = []
    contracts = []
    contract_seq = 1

    for i in range(1, 281):
        emp_id = f"EMP-{i:04d}"
        gender = str(RNG.choice(["Male", "Female"], p=[0.52, 0.48]))
        fname = str(RNG.choice(FIRST_NAMES_M if gender == "Male" else FIRST_NAMES_F))
        lname = str(RNG.choice(LAST_NAMES))
        emp_name = f"{fname} {lname}"
        dept_id = str(RNG.choice(dept_ids, p=dept_weights))
        office = dept_loc[dept_id]
        state_origin = str(RNG.choice(MALAYSIAN_STATES))

        emp_type = str(RNG.choice(["Permanent", "Fixed-Term Contract", "Graduate Trainee"], p=[0.56, 0.22, 0.22]))

        if emp_type == "Graduate Trainee":
            batch = str(RNG.choice(list(BATCH_SCHEDULES.keys()), p=[0.10, 0.12, 0.18, 0.20, 0.22, 0.18]))
            hire_dt = BATCH_SCHEDULES[batch]
            grade = "GT-1"
            base_sal = int(RNG.choice([2500, 2600, 2800, 3000]))
            allowance = int(RNG.choice([200, 250, 300]))
            # 12-month trainee programme contract
            end_dt = hire_dt + pd.DateOffset(months=12) - pd.Timedelta(days=1)
        elif emp_type == "Fixed-Term Contract":
            batch = "Non-Trainee"
            hire_month_offset = int(RNG.integers(0, 34))  # Jan 2024 to Oct 2026
            hire_dt = pd.Timestamp("2024-01-01") + pd.DateOffset(months=hire_month_offset)
            grade = str(RNG.choice(["E1", "E2", "S1"], p=[0.45, 0.40, 0.15]))
            sal_map = {"E1": (3200, 4400), "E2": (4500, 6200), "S1": (6500, 8800)}
            lo, hi = sal_map[grade]
            base_sal = int(round(RNG.integers(lo, hi) / 100) * 100)
            allowance = int(RNG.choice([300, 400, 500]))
            dur_m = int(RNG.choice([12, 18, 24]))
            end_dt = hire_dt + pd.DateOffset(months=dur_m) - pd.Timedelta(days=1)
        else:
            batch = "Non-Trainee"
            hire_month_offset = int(RNG.integers(0, 35))
            hire_dt = pd.Timestamp("2024-01-01") + pd.DateOffset(months=hire_month_offset)
            grade = str(RNG.choice(["E1", "E2", "S1", "M1", "M2"], p=[0.24, 0.32, 0.24, 0.14, 0.06]))
            sal_map = {
                "E1": (3400, 4600), "E2": (4700, 6800), "S1": (7000, 9800),
                "M1": (10000, 14500), "M2": (15000, 21000),
            }
            lo, hi = sal_map[grade]
            base_sal = int(round(RNG.integers(lo, hi) / 100) * 100)
            allowance = int(RNG.choice([400, 500, 750, 1000]))
            end_dt = pd.NaT

        # Determine realistic status / attrition
        term_dt = pd.NaT
        status = "Active"
        if pd.notna(end_dt) and end_dt < AS_OF_DATE:
            # Completed fixed-term / graduate trainee contract
            if emp_type == "Graduate Trainee" and RNG.random() < 0.45:
                # Converted to Permanent alumni (retaining trainee_batch tag) or extended into 2027
                if end_dt < pd.Timestamp("2026-01-01"):
                    emp_type = "Permanent"
                    end_dt = pd.NaT
                    grade = "E1"
                    base_sal = int(base_sal + 800)
                else:
                    end_dt = end_dt + pd.DateOffset(months=12)
                status = "Active"
            else:
                status = "Contract Ended"
                term_dt = end_dt
        else:
            # Voluntary resignation probability (~14% over period)
            months_tenure = max(1, (AS_OF_DATE.year - hire_dt.year) * 12 + (AS_OF_DATE.month - hire_dt.month))
            if months_tenure >= 4 and RNG.random() < 0.14:
                leave_after = int(RNG.integers(3, months_tenure + 1))
                term_dt = hire_dt + pd.DateOffset(months=leave_after) - pd.Timedelta(days=1)
                if term_dt <= AS_OF_DATE:
                    status = "Resigned"
                else:
                    term_dt = pd.NaT

        employees.append({
            "employee_id": emp_id,
            "employee_name": emp_name,
            "gender": gender,
            "state_origin": state_origin,
            "office_location": office,
            "dept_id": dept_id,
            "employment_type": emp_type,
            "job_grade": grade,
            "trainee_batch": batch,
            "hire_date": hire_dt.strftime("%Y-%m-%d"),
            "termination_date": term_dt.strftime("%Y-%m-%d") if pd.notna(term_dt) else "",
            "status": status,
            "is_synthetic": 1,
        })

        # Contract record (for all employees; Permanent has NULL end_date)
        if status == "Resigned":
            c_status = "Terminated Early"
        elif status == "Contract Ended":
            c_status = "Completed"
        elif pd.isna(end_dt):
            c_status = "Active (Permanent)"
        else:
            days_left = (end_dt - AS_OF_DATE).days
            if days_left <= 30:
                c_status = "Expiring <=30 Days"
            elif days_left <= 90:
                c_status = "Expiring 31-90 Days"
            else:
                c_status = "Active (Fixed/Trainee)"

        contracts.append({
            "contract_id": f"CTR-{contract_seq:04d}",
            "employee_id": emp_id,
            "contract_type": emp_type,
            "start_date": hire_dt.strftime("%Y-%m-%d"),
            "end_date": end_dt.strftime("%Y-%m-%d") if pd.notna(end_dt) else "",
            "base_salary_rm": base_sal,
            "allowance_rm": allowance,
            "days_to_expiry": int((end_dt - AS_OF_DATE).days) if (pd.notna(end_dt) and status == "Active") else "",
            "contract_status": c_status,
        })
        contract_seq += 1

    dim_emp = pd.DataFrame(employees)
    fact_contracts = pd.DataFrame(contracts)

    # 2. Generate 24 months of Attendance & Simplified Payroll (2025-01-01 to 2026-12-01)
    pay_months = pd.date_range("2025-01-01", "2026-12-01", freq="MS")
    att_rows = []
    pay_rows = []
    att_seq = 1
    pay_seq = 1

    emp_salary_map = dict(zip(fact_contracts["employee_id"], zip(fact_contracts["base_salary_rm"], fact_contracts["allowance_rm"])))

    for m_dt in pay_months:
        m_str = m_dt.strftime("%Y-%m-%d")
        working_days = int(RNG.choice([20, 21, 22]))
        for emp in employees:
            h_dt = pd.Timestamp(emp["hire_date"])
            t_dt = pd.Timestamp(emp["termination_date"]) if emp["termination_date"] else pd.Timestamp("2099-12-31")
            if not (h_dt <= m_dt and t_dt >= m_dt):
                continue

            al = int(RNG.choice([0, 0, 0, 1, 2, 3], p=[0.45, 0.15, 0.10, 0.15, 0.10, 0.05]))
            mc = int(RNG.choice([0, 0, 1, 2], p=[0.72, 0.10, 0.13, 0.05]))
            upl = int(RNG.choice([0, 0, 0, 1], p=[0.90, 0.05, 0.02, 0.03]))
            present = max(0, working_days - al - mc - upl)
            ot_hrs = int(RNG.choice([0, 0, 2, 4, 6, 10])) if emp["job_grade"] in ("E1", "E2", "GT-1") else 0
            att_rate = round((present / working_days) * 100, 2)

            att_rows.append({
                "attendance_id": att_seq,
                "employee_id": emp["employee_id"],
                "month_date": m_str,
                "working_days": working_days,
                "days_present": present,
                "annual_leave_days": al,
                "medical_leave_days": mc,
                "unpaid_leave_days": upl,
                "overtime_hours": ot_hrs,
                "attendance_rate_pct": att_rate,
            })
            att_seq += 1

            base_sal, allow = emp_salary_map[emp["employee_id"]]
            # Simplified non-statutory payroll calculation (clearly labelled illustrative!)
            upl_deduct = round((base_sal / working_days) * upl, 2)
            ot_pay = round((base_sal / 176.0) * 1.5 * ot_hrs, 2)
            gross_pay = round(base_sal - upl_deduct + allow + ot_pay, 2)
            # Illustrative non-statutory simplified rates (13% employer estimate, 11% employee estimate)
            emp_contrib_est = round(base_sal * 0.13, 2)
            emp_deduct_est = round(base_sal * 0.11, 2)
            net_pay = round(gross_pay - emp_deduct_est, 2)
            total_cost = round(gross_pay + emp_contrib_est, 2)

            pay_rows.append({
                "payroll_id": pay_seq,
                "employee_id": emp["employee_id"],
                "dept_id": emp["dept_id"],
                "pay_month": m_str,
                "base_salary_rm": base_sal,
                "allowance_rm": allow,
                "overtime_pay_rm": ot_pay,
                "unpaid_leave_deduct_rm": upl_deduct,
                "gross_pay_rm": gross_pay,
                "illustrative_employer_contrib_rm": emp_contrib_est,
                "illustrative_employee_deduct_rm": emp_deduct_est,
                "net_pay_rm": net_pay,
                "total_employer_cost_rm": total_cost,
            })
            pay_seq += 1

    fact_attendance = pd.DataFrame(att_rows)
    fact_payroll = pd.DataFrame(pay_rows)

    # 3. Conformed Monthly dim_date (2024-01-01 to 2028-12-01 covering hires, payroll & contract expiries)
    dates = pd.date_range("2024-01-01", "2028-12-01", freq="MS")
    dim_date = pd.DataFrame({
        "date_key": dates.strftime("%Y-%m-%d"),
        "year": dates.year,
        "quarter": dates.quarter,
        "year_quarter": dates.year.astype(str) + "-Q" + dates.quarter.astype(str),
        "month_num": dates.month,
        "month_name": dates.strftime("%B"),
        "month_short": dates.strftime("%b"),
        "year_month": dates.strftime("%Y-%m"),
    })

    # 4. Save identical LF CSVs to data/raw/ (source snapshot) and data/processed/ (Star Schema)
    tables = {
        "dim_date.csv": dim_date,
        "dim_departments.csv": dim_dept,
        "dim_employees.csv": dim_emp,
        "fact_contracts.csv": fact_contracts,
        "fact_attendance_monthly.csv": fact_attendance,
        "fact_payroll_monthly.csv": fact_payroll,
    }
    manifest_files = []
    for fname, df_out in tables.items():
        raw_p = RAW_DIR / fname
        proc_p = PROC_DIR / fname
        df_out.to_csv(raw_p, index=False, lineterminator="\n")
        df_out.to_csv(proc_p, index=False, lineterminator="\n")
        manifest_files.append({"file": fname, "rows": len(df_out), "sha256": sha256_file(raw_p)})

    manifest = {
        "synthetic_disclaimer": "100% SYNTHETIC Malaysian HR & Graduate Trainee Programme dataset (random seed=42). No real individuals or confidential employer data.",
        "payroll_disclaimer": "Simplified illustrative payroll (13% employer estimate / 11% employee estimate). NOT legally compliant Malaysian KWSP/PERKESO/EIS/LHDN PCB statutory calculations.",
        "as_of_date": AS_OF_DATE.strftime("%Y-%m-%d"),
        "generated_at_utc": datetime.now(timezone.utc).isoformat(),
        "files": manifest_files,
    }
    (RAW_DIR / "synthetic_data_manifest.json").write_text(json.dumps(manifest, indent=2), encoding="utf-8")

    # 5. Compute verified reference analytics for all 6 Business Questions
    active_emps = dim_emp[dim_emp["status"] == "Active"]
    latest_pay = fact_payroll[fact_payroll["pay_month"] == "2026-12-01"]
    exp_90 = fact_contracts[fact_contracts["contract_status"].isin(["Expiring <=30 Days", "Expiring 31-90 Days"])]
    exp_30 = fact_contracts[fact_contracts["contract_status"] == "Expiring <=30 Days"]

    dept_costs_dec26 = (
        latest_pay.merge(dim_dept, on="dept_id")
        .groupby(["dept_id", "dept_name"], as_index=False)
        .agg(active_headcount=("employee_id", "nunique"), gross_pay_rm=("gross_pay_rm", "sum"), total_employer_cost_rm=("total_employer_cost_rm", "sum"))
        .sort_values("total_employer_cost_rm", ascending=False)
    )
    batch_dist = dim_emp.groupby(["trainee_batch", "status"], as_index=False).size().rename(columns={"size": "headcount"})

    # Turnover summary for 2026
    exits_2026 = dim_emp[dim_emp["termination_date"].str.startswith("2026", na=False)]
    hires_2026 = dim_emp[dim_emp["hire_date"].str.startswith("2026", na=False)]
    avg_hc_2026 = fact_payroll[fact_payroll["pay_month"].str.startswith("2026")].groupby("pay_month")["employee_id"].nunique().mean()
    turnover_2026_pct = round((len(exits_2026) / avg_hc_2026) * 100, 2)

    summary = {
        "as_of_date": "2026-12-01",
        "row_counts": {k: len(v) for k, v in tables.items()},
        "headline_kpis": {
            "total_employees_ever": int(len(dim_emp)),
            "active_headcount_dec2026": int(len(active_emps)),
            "active_by_type": active_emps["employment_type"].value_counts().to_dict(),
            "dec2026_payroll_headcount": int(latest_pay["employee_id"].nunique()),
            "dec2026_gross_payroll_rm": round(float(latest_pay["gross_pay_rm"].sum()), 2),
            "dec2026_total_employer_cost_rm": round(float(latest_pay["total_employer_cost_rm"].sum()), 2),
            "fy2026_total_employer_cost_rm": round(float(fact_payroll[fact_payroll["pay_month"].str.startswith("2026")]["total_employer_cost_rm"].sum()), 2),
            "contracts_expiring_30d": int(len(exp_30)),
            "contracts_expiring_90d_total": int(len(exp_90)),
            "hires_2026": int(len(hires_2026)),
            "exits_2026": int(len(exits_2026)),
            "avg_headcount_2026": round(float(avg_hc_2026), 1),
            "annual_turnover_rate_2026_pct": turnover_2026_pct,
            "avg_attendance_rate_dec2026_pct": round(float(fact_attendance[fact_attendance["month_date"] == "2026-12-01"]["attendance_rate_pct"].mean()), 2),
        },
        "dec2026_dept_costs": dept_costs_dec26.round(2).to_dict(orient="records"),
        "batch_summary": batch_dist.to_dict(orient="records"),
    }
    (PROC_DIR / "analytics_validation_results.json").write_text(json.dumps(summary, indent=2), encoding="utf-8")
    print(json.dumps(summary, indent=2))


if __name__ == "__main__":
    main()
