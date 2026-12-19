/*
=========================================================
    Silver Layer - Data Loading Procedure
=========================================================

Purpose:
    Loads cleansed and transformed data from the Bronze
    layer into the Silver layer.

Process:
    1. Load CRM and ERP tables.
    2. Clean and standardize data.
    3. Handle duplicates, NULLs, and invalid values.
    4. Apply necessary data transformations.
    5. Track individual and total loading duration.
    6. Handle errors using TRY...CATCH.

Procedure:
    silver.load_silver

Execution:
    EXEC silver.load_silver;

=========================================================
*/

USE DataWarehouse;
GO

CREATE OR ALTER PROCEDURE silver.load_silver AS
BEGIN
	DECLARE @start_time DATETIME, @end_time DATETIME, @batch_start_time DATETIME, @batch_end_time DATETIME;
	BEGIN TRY
        SET @batch_start_time = GETDATE();
        PRINT '================================================';
        PRINT 'Loading Silver Layer';
        PRINT '================================================';

		PRINT '------------------------------------------------';
        PRINT 'Loading CRM Tables';
        PRINT '------------------------------------------------';

	-- =============================================
	-- 1. CRM CUSTOMER INFO
	-- =============================================

	SET @start_time = GETDATE();

	PRINT'>> Truncating Table:silver.crm_cust_info';
	TRUNCATE TABLE silver.crm_cust_info;
	PRINT'>> Insering Data into: silver.crm_cust_info';

	INSERT INTO silver.crm_cust_info (
	cst_id,
	cst_key,
	cst_firstname,
	cst_lastname,
	cst_marital_status,
	cst_gndr,
	cst_create_date)

	SELECT
	cst_id,
	cst_key,
	TRIM(cst_firstname) as cst_firstname,
	TRIM(cst_lastname) as cst_lastname,

	CASE WHEN UPPER(TRIM(cst_marital_status)) ='S' THEN 'Single' 
		WHEN UPPER(TRIM(cst_marital_status))='M' THEN 'Married'
		ELSE 'n/a'
	END cst_marital_status,

	CASE WHEN UPPER(TRIM(cst_gndr)) ='F' THEN 'FEMALE' 
		WHEN UPPER(TRIM(cst_gndr))='M' THEN 'MALE'
		ELSE 'n/a'
	END cst_gndr,

	cst_create_date
	FROM(
	SELECT 
	*,
	ROW_NUMBER() OVER (PARTITION BY cst_id ORDER BY cst_create_date DESC) as flag_last
	FROM bronze.crm_cust_info
	) t WHERE flag_last =1;

	SET @end_time = GETDATE();
        PRINT '>> Load Duration: ' + CAST(DATEDIFF(SECOND, @start_time, @end_time) AS NVARCHAR) + ' seconds';
        PRINT '>> -------------';
		

	-- =============================================
	-- 2. CRM PRODUCT INFO
	-- =============================================

	SET @start_time = GETDATE();

	PRINT'>> Truncating Table : silver.crm_prd_info';
	TRUNCATE TABLE silver.crm_prd_info;
	PRINT'>> Insering Data into : silver.crm_prd_info';

	INSERT INTO silver.crm_prd_info(
		prd_id ,		
		cat_id,
		prd_key,
		prd_nm ,
		prd_cost ,
		prd_line ,
		prd_start_dt ,
		prd_end_dt
	)
	SELECT 
	prd_id,
	REPLACE(SUBSTRING(prd_key,1,5),'-','_') AS cat_id,
	SUBSTRING(prd_key,7,LEN(prd_key)) AS prd_key, -- to join with other table sales details
	prd_nm,
	ISNULL (prd_cost,0) AS prd_cost,
	CASE UPPER(TRIM(prd_line))
		WHEN 'M' THEN 'Mountain'
		WHEN 'R' THEN 'Road'
		WHEN 'S' THEN 'other Sales'
		WHEN 'T' THEN 'Touring'
		ELSE'n/a'
	END AS prd_line,
	CAST(prd_start_dt AS DATE) AS prd_start_dt,
	LEAD(prd_start_dt)OVER(PARTITION BY prd_key ORDER BY prd_start_dt)-1 AS prd_end_dt
	FROM bronze.crm_prd_info;

	SET @end_time = GETDATE();
        PRINT '>> Load Duration: ' + CAST(DATEDIFF(SECOND, @start_time, @end_time) AS NVARCHAR) + ' seconds';
        PRINT '>> -------------';



	-- =============================================
	-- 3. CRM SALES INFO
	-- =============================================

	SET @start_time = GETDATE();

	PRINT'>> Truncating Table : silver.crm_sales_details';
	TRUNCATE TABLE silver.crm_sales_details;
	PRINT'>> Insering Data into : silver.crm_sales_details';

	INSERT INTO silver.crm_sales_details
	(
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
	CASE WHEN sls_order_dt =0 OR LEN( sls_order_dt) !=8 THEN NULL
		 ELSE CAST(CAST(sls_order_dt AS VARCHAR) AS DATE)
	END sls_order_dt,

	CASE WHEN sls_ship_dt =0 OR LEN( sls_ship_dt) !=8 THEN NULL
		 ELSE CAST(CAST(sls_ship_dt AS VARCHAR) AS DATE)
	END sls_ship_dt,

	CASE WHEN sls_due_dt =0 OR LEN( sls_due_dt) !=8 THEN NULL
		 ELSE CAST(CAST(sls_due_dt AS VARCHAR) AS DATE)
	END sls_due_dt,

	CASE WHEN sls_sales IS NULL OR sls_sales <=0 OR sls_sales != sls_quantity * ABS(sls_price)
			THEN sls_quantity * ABS(sls_price)
		ELSE sls_sales
	END AS sls_sales,

	sls_quantity,

	CASE WHEN sls_price iS NULL OR sls_price <= 0
			THEN sls_sales / NULLIF (sls_quantity, 0)
		ELSE sls_price
	END AS sls_price
	FROM bronze.crm_sales_details;

	SET @end_time = GETDATE();
        PRINT '>> Load Duration: ' + CAST(DATEDIFF(SECOND, @start_time, @end_time) AS NVARCHAR) + ' seconds';
        PRINT '>> -------------';


	-- =============================================
	-- 1. ERP  CUST INFO
	-- =============================================

	PRINT '------------------------------------------------';
    PRINT 'Loading ERP Tables';
    PRINT '------------------------------------------------';

	SET @start_time = GETDATE();

	PRINT'>> Truncating Table : silver.erp_cust_az12';
	TRUNCATE TABLE silver.erp_cust_az12;
	PRINT'>> Insering Data into : silver.erp_cust_az12';

	INSERT INTO silver.erp_cust_az12(cid,bdate,gen)

	SELECT 
	--to connect with (crm cust info(cust key)))  table using cid we change cid remove start 3  extra
	CASE WHEN cid LIKE 'NAS%' THEN SUBSTRING(cid,4,LEN(cid))
		ELSE cid
	END AS cid,
	bdate,
	CASE WHEN UPPER(TRIM(gen)) IN('F', 'FEMALE')THEN 'Female' 
		WHEN UPPER(TRIM(gen))IN('M','MALE') THEN 'Male'
		ELSE 'n/a'
	END AS gen
	FROM bronze.erp_cust_az12;

	SET @end_time = GETDATE();
        PRINT '>> Load Duration: ' + CAST(DATEDIFF(SECOND, @start_time, @end_time) AS NVARCHAR) + ' seconds';
        PRINT '>> -------------';


	-- =============================================
	-- 2. ERP  LOC INFO
	-- =============================================

	SET @start_time = GETDATE();

	PRINT'>> Truncating Table : silver.erp_loc_a101';
	TRUNCATE TABLE silver.erp_loc_a101;
	PRINT'>> Insering Data into : silver.erp_loc_a101';

	-- to join compare cid with cst key of crm cust info(remove '-')
	INSERT INTO silver.erp_loc_a101(cid,cntry)

	SELECT 
	REPLACE(cid,'-','')cid,
	CASE WHEN TRIM(cntry) = 'DE' THEN 'Germany'
		WHEN TRIM(cntry) IN ('US', 'USA') THEN 'United States'
		WHEN TRIM(cntry) = '' OR cntry IS NULL THEN 'n/a'
		ELSE TRIM(cntry)
	END AS cntry
	FROM bronze.erp_loc_a101;

	SET @end_time = GETDATE();
        PRINT '>> Load Duration: ' + CAST(DATEDIFF(SECOND, @start_time, @end_time) AS NVARCHAR) + ' seconds';
        PRINT '>> -------------';


	-- =============================================
	-- 3. ERP  CAT INFO
	-- =============================================

	 SET @start_time = GETDATE();

	PRINT'>> Truncating Table : silver.erp_px_cat_g1v2';
	TRUNCATE TABLE silver.erp_px_cat_g1v2;
	PRINT'>> Insering Data into : silver.erp_px_cat_g1v2';

	--connect with crm_prd_info(prd_key) using id
	INSERT INTO silver.erp_px_cat_g1v2(id,cat,subcat,maintenance)

	SELECT
	id,
	cat,
	subcat,
	maintenance
	FROM bronze.erp_px_cat_g1v2;

	SET @end_time = GETDATE();
        PRINT '>> Load Duration: ' + CAST(DATEDIFF(SECOND, @start_time, @end_time) AS NVARCHAR) + ' seconds';
        PRINT '>> -------------';
---------------------------------------------------------------
SET @batch_end_time = GETDATE();
        PRINT '=========================================='
        PRINT 'Loading Silver Layer is Completed';
        PRINT '   - Total Load Duration: ' + CAST(DATEDIFF(SECOND, @batch_start_time, @batch_end_time) AS NVARCHAR) + ' seconds';
        PRINT '=========================================='

    END TRY
    BEGIN CATCH
        PRINT '=========================================='
        PRINT 'ERROR OCCURRED DURING LOADING SILVER LAYER'
        PRINT 'Error Message: ' + ERROR_MESSAGE();
        PRINT 'Error Number: ' + CAST (ERROR_NUMBER() AS NVARCHAR);
        PRINT 'Error State: ' + CAST (ERROR_STATE() AS NVARCHAR);
        PRINT '=========================================='
    END CATCH
END

--EXEC silver.load_silver
