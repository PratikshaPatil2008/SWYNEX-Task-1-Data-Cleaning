# SWYNEX Technologies Internship
## Task 1 – Data Cleaning and Preparation

### 1. Project Overview
The objective of this task was to clean and prepare the Sample Superstore Orders dataset using MySQL.

### 2. Dataset Information
- Dataset: Sample Superstore Orders
- Original Records: 9,994
- Database: swynex_superstore
- Raw Table: orders_raw
- Cleaned Table: orders_clean

### 3. Data Cleaning Performed
- Created a separate cleaned table while preserving the original raw table.
- Converted Order Date and Ship Date into DATE data types.
- Replaced 11 missing postal code values with 'NaN'.
- Checked numerical columns for invalid and missing values.
- Checked for exact duplicate records.
- Checked text columns for unnecessary leading and trailing spaces.
- Verified consistency in ship modes, segments, categories, sub-categories and regions.
- Checked date consistency between order and shipping dates.

### 4. Validation Results
- Original records: 9,994
- Cleaned records: 9,994
- Exact duplicate groups: 0
- Invalid numerical values: 0
- Missing numerical values: 0
- Extra spaces: 0
- Invalid date sequences: 0
- Missing postal codes handled: 11

### 5. Tools Used
- MySQL Workbench
- SQL

### 6. Output Files
- Sample_Superstore_Cleaned.csv
- Task_1_Cleaning.sql
- README.txt

### 7. Conclusion
The dataset was cleaned and validated successfully. The original raw data was preserved, and the cleaned dataset is ready for further analysis.