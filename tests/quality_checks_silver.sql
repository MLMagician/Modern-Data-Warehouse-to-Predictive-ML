/*
===============================================================================
Script: Data Quality Checks (Silver Layer)
Description: Validation checks to prove data integrity and confirm that all 
             Bronze-to-Silver transformations executed successfully.
             Expectation: All queries should return 0 rows or clean distinct lists.
===============================================================================
*/

-- ============================================================================
-- Table: silver.crm_cust_info
-- ============================================================================

-- #1. Check For Nulls or Duplicates in Primary Key (cst_id)
-- Expectation: 0 rows. (Proves ROW_NUMBER() deduplication worked)
SELECT 
    cst_id, 
    COUNT(*) AS total_count
FROM silver.crm_cust_info
GROUP BY cst_id
HAVING COUNT(*) > 1 OR cst_id IS NULL;

-- #2. Quality Check For Unwanted Space 
-- Expectation: 0 rows. (Proves TRIM() worked)
SELECT 
    * 
FROM silver.crm_cust_info 
WHERE cst_firstname != TRIM(cst_firstname)
   OR cst_lastname != TRIM(cst_lastname);

-- #3. Data Standardization & Consistency Check 
-- Expectation: Only 'Male', 'Female', 'n/a' and 'Single', 'Married', 'n/a'
SELECT DISTINCT 
    cst_gndr, 
    cst_marital_status
FROM silver.crm_cust_info;


-- ============================================================================
-- Table: silver.crm_prd_info
-- ============================================================================

-- #1. Check For Nulls or Duplicates in Primary Key (prd_id)
-- Expectation: 0 rows
SELECT 
    prd_id, 
    COUNT(*) AS total_count
FROM silver.crm_prd_info
GROUP BY prd_id
HAVING COUNT(*) > 1 OR prd_id IS NULL;

-- #2. Check Category ID against ERP Master Table (Referential Integrity)
-- Expectation: 0 rows (Checks if your SUBSTRING/REPLACE logic perfectly aligned the keys)
SELECT 
    *
FROM silver.crm_prd_info
WHERE cat_id NOT IN (
    SELECT 
        id 
    FROM silver.erp_px_cat_g1v2
);

-- #3. Check For Nulls or Negative Numbers In prd_cost Column
-- Expectation: 0 rows (Proves ISNULL(prd_cost, 0) worked)
SELECT 
    prd_cost 
FROM silver.crm_prd_info 
WHERE prd_cost < 0 OR prd_cost IS NULL;

-- #4. Data Standardization & Consistency 
-- Expectation: Only 'Mountain', 'Road', 'Other Sales', 'Touring', 'n/a'
SELECT DISTINCT 
    prd_line
FROM silver.crm_prd_info;

-- #5. Check For Invalid Date Orders
-- Expectation: 0 rows (Proves SCD Type 2 LEAD() function correctly calculated end dates)
SELECT 
    *
FROM silver.crm_prd_info
WHERE prd_end_dt < prd_start_dt;

-- ============================================================================
-- Table: silver.crm_sales_details
-- ============================================================================

-- #1. Data Consistency & Math Validation
-- Expectation: 0 rows (Proves negatives were handled and Sales = Quantity * Price)
SELECT 
    * 
FROM silver.crm_sales_details
WHERE sls_sales != sls_quantity * sls_price
   OR sls_sales <= 0 
   OR sls_quantity <= 0 
   OR sls_price <= 0;


-- ============================================================================
-- Table: silver.erp_cust_az12
-- ============================================================================

-- #1. Check for Out-of-Bounds Birthdates
-- Expectation: 0 rows (Proves future dates were converted to NULL)
SELECT * 
FROM silver.erp_cust_az12
WHERE bdate > GETDATE();

-- #2. Data Standardization Check
-- Expectation: Only 'Male', 'Female', 'n/a' (Proves gender normalization worked)
SELECT DISTINCT 
    gen 
FROM silver.erp_cust_az12;

-- ============================================================================
-- Table: silver.erp_loc_a101
-- ============================================================================

-- #1. Check for Unwanted Characters in Integration Key
-- Expectation: 0 rows (Proves hyphens were successfully removed from cid)
SELECT * 
FROM silver.erp_loc_a101
WHERE cid LIKE '%-%';

-- #2. Data Standardization Check
-- Expectation: Clean list of full country names, no 'DE', 'US', 'USA', or blanks
SELECT DISTINCT 
    cntry 
FROM silver.erp_loc_a101;
