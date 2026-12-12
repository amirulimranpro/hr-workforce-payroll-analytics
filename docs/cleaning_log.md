# Cleaning & Preparation Log — Project 03

Because Project 03 uses a cleanly engineered synthetic relational dataset (`python/01_generate_synthetic_hr_data.py`), raw snapshots in `data/raw/` and processed tables in `data/processed/` match 1:1 (`0` rows dropped, `0` fake quality errors injected). Preparation ensured:
1. Standardized ISO `YYYY-MM-DD` dates and Unix LF (`\n`) line endings for seamless MySQL 8.4 `LOAD DATA LOCAL INFILE` and Power BI TMDL import.
2. Explicit nullable `termination_date`, `end_date`, and `days_to_expiry` converted cleanly via `NULLIF(..., '')` in MySQL.
3. Explicit `is_synthetic = 1` flag and `illustrative_*` column naming to enforce ethical transparency and non-statutory payroll disclosure.
