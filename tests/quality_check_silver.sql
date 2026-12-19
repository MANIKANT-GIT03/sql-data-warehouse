/*
=========================================================
    Bronze Layer - Data Quality Checks
=========================================================

Purpose:
    Validate data quality in Bronze CRM and ERP tables
    before transforming and loading into the Silver layer.

Checks Performed:
    1. NULL values and duplicate records.
    2. Unwanted spaces and inconsistent data.
    3. Invalid or out-of-range dates.
    4. Negative, NULL, or inconsistent numeric values.
    5. Data standardization and consistency.

Tables Covered:
    - CRM: Customer, Product, Sales
    - ERP: Customer, Location, Product Category

=========================================================
*/

USE DataWarehouse;
GO

-- =============================================
-- 1. CRM CUSTOMER INFO
-- =============================================

-- check for NULLS or DUPLICATES in primary key
-- Exception : NO result

SELECT 
cst_id,
count(*)
FROM bronze.crm_cust_info
GROUP BY cst_id
HAVING COUNT(*) >1 or cst_id IS NULL

-- check unwanted spaces
-- Exception : NO result
SELECT cst_firstname FROM bronze.crm_cust_info
WHERE cst_firstname != TRIM(cst_firstname)

SELECT cst_lastname FROM bronze.crm_cust_info
WHERE cst_lastname != TRIM(cst_lastname)

SELECT cst_gndr FROM bronze.crm_cust_info
WHERE cst_gndr != TRIM(cst_gndr)

-- data Standardization & Consistency
SELECT DISTINCT cst_gndr
FROM bronze.crm_cust_info

SELECT DISTINCT cst_marital_status
FROM bronze.crm_cust_info


-- =============================================
-- 2. CRM PRODUCT INFO
-- =============================================
SELECT 
prd_id,
count(*)
FROM bronze.crm_prd_info
GROUP BY prd_id
HAVING COUNT(*) >1 or prd_id IS NULL

--Check for unwanted Spaces
--Expectation: No Results
SELECT prd_nm
FROM bronze.crm_prd_info
WHERE prd_nm != TRIM(prd_nm)

--Check for NULLS or Negative Numbers
--Expectation: No Results
SELECT prd_cost
FROM bronze.crm_prd_info
WHERE prd_cost <0 OR prd_cost IS NULL

--Data Standardization & Consistency
SELECT DISTINCT prd_line
FROM bronze.crm_prd_info

-- check for invalid Date Orders
SELECT *
FROM bronze.crm_prd_info
WHERE prd_end_dt < prd_start_dt

-- =============================================
-- 3. CRM SALES INFO
-- =============================================

-- check for invalid dates
SELECT 
NULLIF(sls_ship_dt,0) sls_ship_dt
FROM bronze.crm_sales_details
WHERE sls_ship_dt <=0 
OR LEN( sls_ship_dt) !=8 
OR sls_ship_dt>20500101
OR sls_ship_dt<19000101

--INVALID DATE ORDER

SELECT
*
FROM bronze.crm_sales_details
WHERE sls_order_dt>sls_ship_dt OR sls_order_dt> sls_due_dt

--Check Data Consistency: Between Sales, Quantity, and Price
-->> Sales = Quantity * Price
-->> Values must not be NULL, zero, or negative.
SELECT DISTINCT
sls_sales,
sls_quantity,
sls_price
FROM bronze.crm_sales_details
WHERE sls_sales != sls_quantity * sls_price
OR sls_sales IS NULL OR sls_quantity IS NULL OR sls_price IS NULL
OR sls_sales <= 0 OR sls_quantity <= 0 OR sls_price <= 0
ORDER BY sls_sales,sls_quantity,sls_price

-- =============================================
-- 1. ERP  CUST INFO
-- =============================================
--
--Identify Out-of-Range Dates
SELECT DISTINCT
bdate
FROM bronze.erp_cust_az12
WHERE bdate < '1924-01-01' OR bdate > GETDATE()

--Data Standardization & Consistency
SELECT DISTINCT gen 
FROM bronze.erp_cust_az12

-- =============================================
-- 2. ERP  LOC INFO
-- =============================================

--Data Standardization & Consistency

SELECT DISTINCT cntry
FROM bronze.erp_loc_a101
ORDER BY cntry

-- =============================================
-- 3. ERP  CAT INFO
-- =============================================

--check for unwanted spaces
SELECT * FROM bronze.erp_px_cat_g1v2
WHERE cat != TRIM(cat) OR subcat != TRIM(subcat) OR maintenance != TRIM(maintenance)

--Data Standardization & Consistency
SELECT DISTINCT
subcat
FROM bronze.erp_px_cat_g1v2

SELECT DISTINCT
cat
FROM bronze.erp_px_cat_g1v2

SELECT DISTINCT
maintenance
FROM bronze.erp_px_cat_g1v2
