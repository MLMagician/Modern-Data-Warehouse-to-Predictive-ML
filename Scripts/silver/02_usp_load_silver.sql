/*
===============================================================================
Stored Procedure: Load Silver Layer (Bronze -> Silver)
===============================================================================
Script Purpose:
    This stored procedure performs the ETL (Extract, Transform, Load) process to 
    populate the 'silver' schema tables from the 'bronze' schema.
    
    Actions Performed:
        - Truncates Silver tables.
        - Applies data standardization, deduplication, and referential integrity checks.
        - Imputes missing financial metrics and handles Slowly Changing Dimensions (SCD).
        - Inserts transformed and cleansed data from Bronze into Silver tables.
        
Parameters:
    None. 
    This stored procedure does not accept any parameters or return any values.

Usage Example:
    EXEC silver.load_silver;
===============================================================================
*/

CREATE OR ALTER PROCEDURE silver.load_silver AS
BEGIN
	DECLARE @start_time DATETIME, @end_time DATETIME, @batch_start_time DATETIME, @batch_end_time DATETIME;
	BEGIN TRY
		SET @batch_start_time = GETDATE(); 
		PRINT '================================================='; 
		PRINT 'Loading Silver Layer'; 
		PRINT '================================================='; 

		PRINT '-------------------------------------------------'; 
		PRINT 'Loading CRM Tables' 
		PRINT '-------------------------------------------------';

		-- ====================================================================
		-- 1. Transform & Load: silver.crm_cust_info
		-- ====================================================================
		SET @start_time = GETDATE(); -- Added to initialize timer
		PRINT '>> Truncating Data Into: silver.crm_cust_info';
		TRUNCATE TABLE silver.crm_cust_info;
		PRINT '>> Inserting Data Into: silver.crm_cust_info';
		INSERT INTO silver.crm_cust_info ( 
			cst_id, 
			cst_key,
			cst_firstname, 
			cst_lastname, 
			cst_marital_status,
			cst_gndr, 
			cst_create_date
		) 
		SELECT 
			cst_id,
			cst_key,
			-- Transformation: Remove hidden spaces from string columns
			TRIM(cst_firstname) AS cst_firstname, 
			TRIM(cst_lastname) AS cst_lastname,
			-- Transformation: Normalize low-cardinality flags into readable terms
			CASE 
				WHEN UPPER(TRIM(cst_marital_status)) = 'S' THEN 'Single'   
				WHEN UPPER(TRIM(cst_marital_status)) = 'M' THEN 'Married'	  
				ELSE 'n/a'
			END AS cst_marital_status,
			CASE 
				WHEN UPPER(TRIM(cst_gndr)) = 'F' THEN 'Female'
				WHEN UPPER(TRIM(cst_gndr)) = 'M' THEN 'Male'
				ELSE 'n/a'
			END AS cst_gndr,
			cst_create_date
		FROM (
			-- Transformation: Handle duplicates by retaining only the most recent record per customer
			SELECT 
				*,
				ROW_NUMBER() OVER (PARTITION BY cst_id ORDER BY cst_create_date DESC) AS flag_last 
			FROM bronze.crm_cust_info
			WHERE cst_id IS NOT NULL
		) t 
		WHERE flag_last = 1;
		SET @end_time = GETDATE();
		PRINT '>> Load Duration: ' + CAST(DATEDIFF(SECOND, @start_time, @end_time) AS NVARCHAR) + ' seconds';
		PRINT '>> ---------------------------';

		-- ====================================================================
		-- 2. Transform & Load: silver.crm_prd_info
		-- ====================================================================
		SET @start_time = GETDATE();
		PRINT '>> Truncating Data Into: silver.crm_prd_info';
		TRUNCATE TABLE silver.crm_prd_info;
		PRINT '>> Inserting Data Into: silver.crm_prd_info';
		INSERT INTO silver.crm_prd_info ( 
			prd_id,
			cat_id,
			prd_key,
			prd_nm,
			prd_cost,
			prd_line,
			prd_start_dt,
			prd_end_dt
		)
		SELECT 
			prd_id, 
			-- Transformation: Extract category ID and standardize hyphen to underscore
			REPLACE(SUBSTRING(prd_key, 1, 5), '-', '_') AS cat_id,
			
			-- Transformation: Isolate the core product key from the composite string
			SUBSTRING(prd_key, 7, LEN(prd_key)) AS prd_key,
			prd_nm,
			-- Transformation: Impute missing costs with 0
			ISNULL(prd_cost, 0) AS prd_cost,

			-- Transformation: Map product line codes to full business descriptions
			CASE UPPER(TRIM(prd_line)) 
				WHEN 'M' THEN 'Mountain'
				WHEN 'R' THEN 'Road'
				WHEN 'S' THEN 'Other Sales'
				WHEN 'T' THEN 'Touring'
				ELSE 'n/a'
			END AS prd_line, 
			CAST(prd_start_dt AS DATE) AS prd_start_dt, 
			-- Transformation: Calculate valid historical product end dates (SCD Type 2) using 
			-- the next chronological start date
			CAST(
				LEAD(prd_start_dt) OVER (PARTITION BY prd_key ORDER BY prd_start_dt)-1 
				AS DATE
			) AS prd_end_dt
		FROM bronze.crm_prd_info;
		SET @end_time = GETDATE();
		PRINT '>> Load Duration: ' + CAST(DATEDIFF(SECOND, @start_time, @end_time) AS NVARCHAR) + ' seconds'
		PRINT '>> ---------------------------';

		-- ====================================================================
		-- 3. Transform & Load: silver.crm_sales_details
		-- ====================================================================
		SET @start_time = GETDATE();
		PRINT '>> Truncating Data Into: silver.crm_sales_details';
		TRUNCATE TABLE silver.crm_sales_details;
		PRINT '>> Inserting Data Into: silver.crm_sales_details';
		INSERT INTO silver.crm_sales_details(
			sls_ord_num,
			sls_prd_key,
			sls_cust_id,
			sls_order_dt,
			sls_ship_dt,
			sls_due_dt,
			sls_sales,
			sls_quantity,
			sls_price
		)
		SELECT 
			sls_ord_num,
			sls_prd_key, 
			sls_cust_id,
			-- Transformation: Handle invalid dates (zeroes or incorrect lengths) as NULL and cast to DATE
			CASE WHEN sls_order_dt = 0 OR LEN(sls_order_dt) != 8 THEN NULL
				 ELSE CAST(CAST(sls_order_dt AS VARCHAR) AS DATE) 
			END AS sls_order_dt,
			CASE WHEN sls_ship_dt = 0 OR LEN(sls_ship_dt) != 8 THEN NULL 
				 ELSE CAST(CAST(sls_ship_dt AS VARCHAR) AS DATE)
			END AS sls_ship_dt, 
			CASE WHEN sls_due_dt = 0 OR LEN(sls_due_dt) != 8 THEN NULL 
			ELSE CAST(CAST(sls_due_dt AS VARCHAR) AS DATE)
			END AS sls_due_dt, 
			-- Transformation: Recalculate missing or incorrect sales using Quantity and Price
			CASE WHEN sls_sales IS NULL OR sls_sales <= 0 OR sls_sales != sls_quantity * ABS(sls_price)
				 THEN sls_quantity * ABS(sls_price)
				 ELSE sls_sales
			END AS sls_sales, 
			ABS(sls_quantity) AS sls_quantity, 
			-- Transformation: Derive missing prices using Sales/Quantity, 
			-- and prevent divide-by-zero errors
			CASE WHEN sls_price IS NULL OR sls_price <= 0 
				 THEN sls_sales / NULLIF(sls_quantity, 0)
				 ELSE sls_price
			END AS sls_price 
		FROM bronze.crm_sales_details;
		SET @end_time = GETDATE(); 
		PRINT '>>Load Duration; ' + CAST(DATEDIFF(SECOND, @start_time, @end_time) AS NVARCHAR) + ' seconds'
		PRINT '>>---------------------------';
		
		-- ====================================================================
		-- 4. Transform & Load: silver.erp_cust_az12
		-- ====================================================================
		SET @start_time = GETDATE();
		PRINT '>> Truncating Data Into: silver.erp_cust_az12';
		TRUNCATE TABLE silver.erp_cust_az12;
		PRINT '>> Inserting Data Into: silver.erp_cust_az12';
		INSERT INTO silver.erp_cust_az12 ( 
			cid,	
			bdate,
			gen
		)
		SELECT
			-- Transformation: Identify and remove 'NAS' prefix to align with CRM customer keys
			CASE WHEN cid LIKE 'NAS%' THEN SUBSTRING(cid, 4, LEN(cid))
				 ELSE cid
			END AS cid, 
			-- Transformation: Nullify invalid future birthdates
			CASE WHEN bdate > GETDATE() THEN NULL 
				 ELSE bdate
			END AS bdate, 
			-- Transformation: Normalize gender categories
			CASE WHEN UPPER(TRIM(gen)) IN ('F', 'FEMALE') THEN 'Female'
				 WHEN UPPER(TRIM(gen)) IN ('M', 'MALE') THEN 'Male'
				 ELSE 'n/a' 
			END AS gen
		FROM bronze.erp_cust_az12;
		SET @end_time = GETDATE(); 
		PRINT '>> Load Duration ' + CAST(DATEDIFF(SECOND, @start_time, @end_time) AS NVARCHAR) + ' seconds';
		PRINT '>> --------------------------';

		-- ====================================================================
		-- 5. Transform & Load: silver.erp_loc_a101
		-- ====================================================================
		SET @start_time = GETDATE(); 
		PRINT '>> Truncating Data Into: silver.erp_loc_a101';
		TRUNCATE TABLE silver.erp_loc_a101;
		PRINT '>> Inserting Data Into: silver.erp_loc_a101';
		INSERT INTO silver.erp_loc_a101 ( 
			cid,
			cntry
		)
		SELECT   
			-- Transformation: Remove hyphens from IDs to align with CRM customer keys
			REPLACE(cid, '-', '') AS cid,

			-- Transformation: Normalize country codes to full geographic names
			CASE WHEN TRIM(cntry) = 'DE' THEN 'Germany'
				 WHEN TRIM(cntry) IN ('US', 'USA') THEN 'United States'
				 WHEN TRIM(cntry) = '' OR cntry IS NULL THEN 'n/a'
				 ELSE TRIM(cntry) 
			END AS cntry
		FROM bronze.erp_loc_a101;
		SET @end_time = GETDATE(); 
		PRINT '>> Load Duration ' + CAST(DATEDIFF(SECOND, @start_time, @end_time) AS NVARCHAR) + ' seconds';
		PRINT '>> --------------------------';


		-- ====================================================================
		-- 6. Transform & Load: silver.erp_px_cat_g1v2
		-- ====================================================================
		PRINT '>> Truncating Data Into: silver.erp_px_cat_g1v2'
		TRUNCATE TABLE silver.erp_px_cat_g1v2
		PRINT '>> Inserting Data Into: silver.erp_px_cat_g1v2 ';
		INSERT INTO silver.erp_px_cat_g1v2 
		(id,cat,subcat,maintenance)
		SELECT 
			id,
			cat,
			subcat,
			maintenance
		FROM bronze.erp_px_cat_g1v2;
		SET @end_time = GETDATE(); 
		PRINT '>> Load Duration: ' + CAST(DATEDIFF(SECOND, @start_time, @end_time) AS NVARCHAR) + ' seconds'; 
		PRINT '>> ---------------------------';  

		SET @batch_end_time = GETDATE();
		PRINT '================================================';
		PRINT 'Loading Silver Layer Is Completed';
		PRINT ' >> Total Load Duration : ' + CAST(DATEDIFF(SECOND, @batch_start_time, @batch_end_time) AS NVARCHAR) + ' seconds';
		PRINT '================================================';

	END TRY
	BEGIN CATCH
		PRINT '=================================================';
		PRINT 'ERROR OCCURED DURING LOADING SILVER LAYER'
		PRINT 'Error Message ' + ERROR_MESSAGE(); 
		PRINT 'Error Number ' + CAST(ERROR_NUMBER() AS NVARCHAR); 
		PRINT 'Error State ' + CAST(ERROR_STATE() AS NVARCHAR);
		PRINT '=================================================';
	END CATCH
END