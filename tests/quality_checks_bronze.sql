/*
===============================================================================
Script: Data Quality Checks (Bronze Layer)
Description: Diagnostic queries to profile data, identify anomalies, and 
             document referential integrity issues in the raw Bronze layer.
===============================================================================
*/

-- ============================================================================
-- Table: bronze.crm_cust_info
-- ============================================================================

-- #1. Check For Nulls or Duplicates in Primary Key (cst_id)
-- Expectation: A primary key must be unique and not null.
-- Result: Duplicates found. Will resolve using ROW_NUMBER() based on date created.
SELECT 
    cst_id, 
    COUNT(*) AS total_count
FROM bronze.crm_cust_info
GROUP BY cst_id
HAVING COUNT(*) > 1 OR cst_id IS NULL;

-- Investigating the duplicate record manually:
SELECT 
    * 
FROM bronze.crm_cust_info
WHERE cst_id = 29466;  

-- #2. Quality Check For Unwanted Space 
-- Expectation: No Result
-- Result: 15 Rows Found in firstname, 17 Rows in lastname. Requires TRIM().
SELECT 
    * 
FROM bronze.crm_cust_info 
WHERE cst_firstname != TRIM(cst_firstname);

SELECT 
    * 
FROM bronze.crm_cust_info 
WHERE cst_lastname != TRIM(cst_lastname);

SELECT 
    * 
FROM bronze.crm_cust_info 
WHERE cst_marital_status != TRIM(cst_marital_status);

SELECT 
    * 
FROM bronze.crm_cust_info 
WHERE cst_gndr != TRIM(cst_gndr);

-- #3. Data Standardization & Consistency Check 
-- Expectation: Clean, standardized categorical values.
-- Result: 3 distinct values for both gender and marital status (including NULL).
SELECT DISTINCT 
    cst_gndr, 
    cst_marital_status
FROM bronze.crm_cust_info;


-- ============================================================================
-- Table: bronze.crm_prd_info
-- ============================================================================

-- #1. Check For Nulls or Duplicates in Primary Key (prd_id)
-- Expectation: No Result 
-- Result: Clean. No duplicates or nulls.
SELECT 
    prd_id, 
    COUNT(*) AS total_count
FROM bronze.crm_prd_info
GROUP BY prd_id
HAVING COUNT(*) > 1 OR prd_id IS NULL;

-- #2. Check Category ID against ERP Master Table (Referential Integrity)
-- Expectation: No Result. All extracted IDs in CRM should exist in ERP.
-- Result: Returns 7 rows (Orphan Records).
SELECT 
    *
FROM bronze.crm_prd_info
WHERE REPLACE(SUBSTRING(prd_key, 1, 5), '-', '_') NOT IN (
    SELECT DISTINCT 
        id 
    FROM bronze.erp_px_cat_g1v2
);

-- #3. Check Product Key against Sales Details Table
-- Expectation: We may see some products without sales (unsold inventory).
-- Result: Returns 220 rows. Valid unsold products, no transformation needed.
SELECT 
    *
FROM bronze.crm_prd_info
WHERE SUBSTRING(prd_key, 7, LEN(prd_key)) NOT IN (
    SELECT DISTINCT 
        sls_prd_key 
    FROM bronze.crm_sales_details
);

-- #4. Check For Unwanted Spaces in Product Name (prd_nm) Column
-- Expectation: No Results
-- Result: Clean. No transformation needed.
SELECT 
    prd_nm 
FROM bronze.crm_prd_info
WHERE prd_nm != TRIM(prd_nm);

-- #5. Check For Nulls or Negative Numbers In prd_cost Column
-- Expectation: No Results
-- Result: No negative values but Two Nulls found. 
SELECT 
    prd_cost 
FROM bronze.crm_prd_info 
WHERE prd_cost < 0 OR prd_cost IS NULL;

-- #6. Data Standardization & Consistency 
-- Expectation: Standardized product line codes.
-- Result: Contains 5 distinct values including NULL. 
SELECT DISTINCT 
    prd_line
FROM bronze.crm_prd_info;

-- #7. Check For Invalid Date Orders
-- Expectation: End date must not be earlier than the start date
-- Result: 200 rows found.
SELECT 
    *
FROM bronze.crm_prd_info
WHERE prd_end_dt < prd_start_dt;


-- ============================================================================
-- Table: bronze.crm_sales_details
-- ============================================================================

-- #1. Check for Invalid Order Numbers (Spaces or NULLs)
-- Expectation: Order numbers should not be NULL and should not have spaces.
-- Result: Clean. No invalid order numbers or unwanted spaces found.
SELECT 
    sls_ord_num
FROM bronze.crm_sales_details
WHERE TRIM(sls_ord_num) != sls_ord_num 
   OR sls_ord_num IS NULL;

-- #2. Check Integrity of Foreign Keys (Referential Integrity)
-- Expectation: Every sales record must be tied to a valid product and customer. 
-- Result: Clean. No orphaned records or "ghost sales" found in either column.

-- Checking Product Key (sls_prd_key)
SELECT 
    * 
FROM bronze.crm_sales_details
WHERE sls_prd_key NOT IN (
    SELECT 
        SUBSTRING(prd_key, 7, LEN(prd_key)) 
    FROM bronze.crm_prd_info
);

-- Checking Customer ID (sls_cust_id)
SELECT 
    * 
FROM bronze.crm_sales_details
WHERE sls_cust_id NOT IN (
    SELECT 
        cst_id 
    FROM bronze.crm_cust_info
);

-- #3. Check For Invalid Date columns
-- Expectation: Dates must be valid, 8 characters, and within range.
-- Result: 19 invalid order dates found (17 NULLs, 2 malformed lengths/values). 
-- Shipping and due dates are clean.

-- Check on sls_order_dt 
SELECT 
	NULLIF(sls_order_dt, 0) AS sls_order_dt
FROM bronze.crm_sales_details
WHERE sls_order_dt <= 0 
   OR LEN(sls_order_dt) != 8 
   OR sls_order_dt < 19000101 
   OR sls_order_dt > 20500101;

-- Check on sls_ship_dt
SELECT 
    NULLIF(sls_ship_dt, 0) AS sls_ship_dt 
FROM bronze.crm_sales_details
WHERE sls_ship_dt <= 0 
   OR LEN(sls_ship_dt) != 8
   OR sls_ship_dt < 19000101 
   OR sls_ship_dt > 20500101;

-- Check on sls_due_dt
SELECT 
    NULLIF(sls_due_dt, 0) AS sls_due_dt 
FROM bronze.crm_sales_details
WHERE sls_due_dt <= 0 
   OR LEN(sls_due_dt) != 8
   OR sls_due_dt < 19000101 
   OR sls_due_dt > 20500101;

-- Check for Invalid Date Orders 
-- Expectation: Order date cannot be after shipping or due date.
-- Result: Clean. Chronological order is intact.
SELECT 
    * 
FROM bronze.crm_sales_details
WHERE sls_order_dt > sls_ship_dt 
   OR sls_order_dt > sls_due_dt;

-- #4. Check Data Consistency: Between Sales, Quantity and Price
-- Expectation: Sales = Quantity * Price. Values must not be NULL, ZERO or Negative.
-- Result: 35 rows found with broken math. Sales/Price columns contain NULLs, 
-- negatives, and zeros. Requires imputation.
SELECT DISTINCT 
    sls_sales, 
    sls_quantity, 
    sls_price
FROM bronze.crm_sales_details
WHERE sls_sales != sls_price * sls_quantity
   OR sls_sales IS NULL 
   OR sls_price IS NULL 
   OR sls_quantity IS NULL
   OR sls_sales <= 0 
   OR sls_price <= 0 
   OR sls_quantity <= 0 
ORDER BY 
    sls_sales, 
    sls_quantity, 
    sls_price;


-- ============================================================================
-- Table: bronze.erp_cust_az12
-- ============================================================================

-- #1. Referential Integrity 
-- Expectation: cid column connects to CRM customer info table.
-- Result: No orphaned records.
SELECT 
    cid, 
    bdate, 
    gen
FROM bronze.erp_cust_az12
WHERE 
CASE WHEN cid LIKE 'NAS%' THEN SUBSTRING(cid, 4, LEN(cid))
	ELSE cid
END NOT IN (
	SELECT DISTINCT 
		cst_key 
	FROM bronze.crm_cust_info
);

-- #2. Identify Out-Of-Range Dates 
-- Expectation: No Result
-- Result: Dates found outside acceptable ranges.
SELECT DISTINCT 
    cid, 
    bdate, 
    gen
FROM bronze.erp_cust_az12
WHERE bdate < '1926-01-01' 
   OR bdate > GETDATE();

-- #3. Data Standardization and Consistency 
-- Expectation: Clean gender column.
-- Result: 6 distinct values found. Requires transformation.
SELECT DISTINCT 
    gen
FROM bronze.erp_cust_az12;


-- ============================================================================
-- Table: bronze.erp_loc_a101
-- ============================================================================

-- #1. Referential Integrity 
-- Expectation: cid column connects to CRM customer info table.
-- Result: Clean.
SELECT 
    REPLACE(cid, '-', '') AS cid, 
    cntry
FROM bronze.erp_loc_a101
WHERE REPLACE(cid, '-', '') NOT IN (
	SELECT 
        cst_key 
    FROM bronze.crm_cust_info
);

-- #2. Data Standardization and Consistency 
-- Expectation: Clean country names.
-- Result: 11 distinct values found. Needs standardization.
SELECT DISTINCT 
    cntry 
FROM bronze.erp_loc_a101;


-- ============================================================================
-- Table: bronze.erp_px_cat_g1v2
-- ============================================================================

-- #1. Referential Integrity 
-- Expectation: Category IDs map to product info table.
-- Result: 1 record found (empty shelf). No transformation needed.
SELECT 
    id
FROM bronze.erp_px_cat_g1v2
WHERE id NOT IN (
    SELECT 
        REPLACE(SUBSTRING(prd_key, 1, 5), '-', '_') 
    FROM bronze.crm_prd_info
);

-- Investigating the empty category:
SELECT 
    *
FROM bronze.erp_px_cat_g1v2
WHERE id = 'CO_PD';

-- #2. Check for unwanted spaces 
-- Expectation: No Results.
-- Result: Clean.
SELECT 
    * 
FROM bronze.erp_px_cat_g1v2
WHERE cat != TRIM(cat) 
   OR subcat != TRIM(subcat)
   OR maintenance != TRIM(maintenance);

-- #3. Data Standardization & Consistency 
-- Expectation: Clean low-cardinality columns.
SELECT DISTINCT 
    cat 
FROM bronze.erp_px_cat_g1v2;

SELECT DISTINCT 
    subcat 
FROM bronze.erp_px_cat_g1v2;

SELECT DISTINCT 
    maintenance 
FROM bronze.erp_px_cat_g1v2;

--=========================*************************============================