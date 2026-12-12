/*
===============================================================================
Quality Checks: Gold Layer
===============================================================================
Script Purpose:
    This script validates the integrity, consistency, and accuracy of the 
    Gold Layer views (Star Schema). 
	It checks for:
    - Uniqueness of surrogate keys and business keys in dimension views.
    - Data standardization after cross-system (CRM + ERP) integration.
    - Referential (Foreign Key) integrity between fact and dimension views.

Usage Notes:
    - Run these checks after creating or updating Gold Layer views.
    - Expected Result for all integrity/uniqueness checks: No rows returned.
===============================================================================
*/

-- =============================================================================
-- 1. Checking 'gold.dim_customers'
-- =============================================================================

-- Check 1: Uniqueness of Surrogate Key & Business Key
-- Ensures LEFT JOINs (CRM + ERP) did not introduce duplicate customer records.
-- Expectation: No results

-- 1a: Surrogate Key Uniqueness (Star Schema / BI Contract)
SELECT 
	customer_key, 
	COUNT(*) AS duplicate_count
FROM gold.dim_customers
GROUP BY customer_key 
HAVING COUNT(*) > 1;

-- 1b: Business Key Uniqueness (Catches duplicate rows from joins hidden by ROW_NUMBER)
SELECT 
	customer_id, 
	COUNT(*) AS duplicate_count
FROM gold.dim_customers
GROUP BY customer_id
HAVING COUNT(*) > 1

/*
"I check customer_key to validate the Star Schema primary key contract for 
downstream tools like Power BI—especially if this view is ever materialized 
into a physical table later. I also check customer_id because ROW_NUMBER() 
hides duplicate rows; if a Silver LEFT JOIN accidentally duplicates a customer, 
customer_key still looks unique, but customer_id catches it immediately."
*/

-- Check 1c: Data Standardization & Consistency (Gender Column)
-- Makes sure CRM and ERP gender values merged cleanly.
-- Expectation: Only 3 distinct values ('Male', 'Female', 'n/a')
SELECT DISTINCT
	gender
FROM gold.dim_customers;

-- =============================================================================
-- 2. Checking 'gold.dim_products'
-- =============================================================================

-- Check 2a: Surrogate Key Uniqueness (Star Schema / BI Contract)
-- Expectation: No results

SELECT 
	product_key, 
	COUNT(*) AS duplicate_count
FROM gold.dim_products
GROUP BY product_key 
HAVING COUNT(*) > 1;

-- Check 2b: Business Key Uniqueness (Catches duplicate rows from joins hidden by ROW_NUMBER)
-- Expectation: No results

SELECT 
	product_id,
	COUNT(*) AS duplicate_count
FROM gold.dim_products
GROUP BY product_id
HAVING COUNT(*) > 1;

-- =============================================================================
-- 3. Checking 'gold.fact_sales' (Foreign Key Integrity)
-- =============================================================================

-- Check 3: Data Model Connectivity (Customers & Products)
-- Every sale in fact_sales must belong to a valid customer in dim_customers
-- and a valid product in dim_products (otherwise we have "orphan" revenue with
-- no owner, or sales recorded for a product missing from the catalog).
--
-- Note: A customer or product existing in a dimension without appearing in
-- fact_sales is normal (e.g., a registered customer who hasn't ordered yet,
-- or a product with no sales yet).
-- Expectation: No results

SELECT * 
FROM gold.fact_sales f 
LEFT JOIN gold.dim_customers c 
ON f.customer_key = c.customer_key
LEFT JOIN gold.dim_products p 
ON f.product_key = p.product_key 
WHERE c.customer_key IS NULL 
OR	  p.product_key IS NULL;
