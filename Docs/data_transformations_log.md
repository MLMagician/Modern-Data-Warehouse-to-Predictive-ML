## Data Transformations Log (Bronze to Silver Layer)

### Overview
This document outlines the business rules and data standardization logic applied during the ETL process to load the Silver Layer. The primary objectives of this layer are to enforce data quality, ensure referential integrity across systems, and prepare the dataset for downstream analytical (Gold) reporting.

### 1. CRM Tables

#### `silver.crm_cust_info`  
* **Deduplication:** Retained only the most recent record per customer (`cst_id`) based on the latest `cst_create_date` using the `ROW_NUMBER()` window function.
* **Data Standardization:** 
  * Removed leading and trailing whitespace from `cst_firstname` and `cst_lastname`.
  * Normalized low-cardinality `cst_marital_status` flags ('S' -> 'Single', 'M' -> 'Married', default -> 'n/a').
  * Normalized `cst_gndr` flags ('F' -> 'Female', 'M' -> 'Male', default -> 'n/a').

#### `silver.crm_prd_info`
* **Key Standardization:** 
  * Extracted `cat_id` from the composite `prd_key` string and standardized hyphen delimiters to underscores to align with ERP master data.
  * Isolated the core `prd_key` for downstream joins.
* **Data Imputation:** Handled `NULL` values in `prd_cost` by replacing them with `0`.
* **Standardization:** Mapped abbreviated `prd_line` codes to descriptive business terms ('M' -> 'Mountain', 'R' -> 'Road', 'S' -> 'Other Sales', 'T' -> 'Touring').
* **Date Formatting & SCD Type 2 Logic:** 
  * Cast `prd_start_dt` to a standard SQL `DATE` format.
  * Calculated valid historical product end dates (`prd_end_dt`) by dynamically subtracting one day from the next chronological start date using the `LEAD()` window function.

#### `silver.crm_sales_details`
* **Date Handling:** Cleansed invalid date integers (e.g., `0` or non-8-digit lengths) to `NULL` and cast valid entries to ISO standard `DATE` formats for `sls_order_dt`, `sls_ship_dt`, and `sls_due_dt`.
* **Mathematical Imputation & Correction:**
  * Enforced absolute values on `sls_quantity` to resolve invalid negative inventory entries.
  * Recalculated missing, negative, or mathematically incorrect `sls_sales` values using the formula: `Sales = Quantity * ABS(Price)`.
  * Derived missing or invalid `sls_price` values using the formula: `Price = Sales / Quantity`. 
  * *Note: Utilized `NULLIF(sls_quantity, 0)` in price derivation to prevent divide-by-zero pipeline failures.*

---

### 2. ERP Tables

#### `silver.erp_cust_az12`
* **Referential Integrity:** Identified and stripped the 'NAS' prefix from `cid` to ensure alignment with CRM customer keys.
* **Data Validation:** Handled out-of-range, future birthdates (`bdate > GETDATE()`) by converting them to `NULL`.
* **Standardization:** Normalized mixed-case and abbreviated gender codes to standard business terms ('Female', 'Male', 'n/a').

#### `silver.erp_loc_a101`
* **Referential Integrity:** Removed hyphens from `cid` to enable clean joins with the CRM system.
* **Standardization:** Normalized abbreviated and inconsistent country codes (`cntry`) to full geographic names (e.g., 'DE' -> 'Germany', 'US'/'USA' -> 'United States', blanks/NULLs -> 'n/a').

#### `silver.erp_px_cat_g1v2`
* **Direct Load:** Data was structurally sound, loaded directly from Bronze with no additional transformations.
