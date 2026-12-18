/*
Purpose:
    Creates a stored procedure to load raw CRM and ERP CSV
    data into the Bronze layer using BULK INSERT.

Process:
    Truncates existing data, loads fresh data, displays row
    counts, tracks execution time, and handles errors using
    TRY...CATCH.
*/

EXECUTE bronze.load_bronze


CREATE OR ALTER PROCEDURE bronze.load_bronze AS
BEGIN
	DECLARE @start_time DATETIME, @end_time DATETIME, @batch_start_time DATETIME, @batch_end_time DATETIME;
	BEGIN TRY
		SET @batch_start_time =GETDATE();
		PRINT'=================================';
		PRINT'LOADING BRONZE LAYER';
		PRINT'=================================';

		PRINT'---------------------------------';
		PRINT'loading CRM tables';
		PRINT'---------------------------------';

		SET @start_time=GETDATE();
		PRINT'>> Truncating Table: bronze.crm_cust_info ';
		TRUNCATE TABLE bronze.crm_cust_info;
		PRINT'>> Inserting Data Into: bronze.crm_cust_info';
		BULK INSERT bronze.crm_cust_info
		FROM 'E:\MANIKANT RAJ\PROJECT RESOURCES\sql-data-warehouse-project-main\01_datasets\source_crm\cust_info.csv'
		WITH (
		FIRSTROW =2,
		FIELDTERMINATOR=',',
		TABLOCK
		);		
		SELECT * FROM bronze.crm_cust_info;
		SELECT COUNT(*) FROM bronze.crm_cust_info;
		SET @end_time =GETDATE();
		PRINT'>> LOAD Duration: '+ CAST(DATEDIFF(SECOND, @start_time,@end_time) AS NVARCHAR)+'seconds';
		PRINT'>>--------------'

		SET @start_time=GETDATE();
		PRINT'>> Truncating Table: bronze.crm_prd_info ';
		TRUNCATE TABLE bronze.crm_prd_info;
		PRINT'>> Inserting Data Into: bronze.crm_prd_info';
		BULK INSERT bronze.crm_prd_info
		FROM 'E:\MANIKANT RAJ\PROJECT RESOURCES\sql-data-warehouse-project-main\01_datasets\source_crm\prd_info.csv'
		WITH (
		FIRSTROW =2,
		FIELDTERMINATOR=',',
		TABLOCK
		);
		SELECT * FROM bronze.crm_prd_info;
		SELECT COUNT(*) FROM bronze.crm_prd_info;
		SET @end_time =GETDATE();
		PRINT'>> LOAD Duration: '+ CAST(DATEDIFF(SECOND, @start_time,@end_time) AS NVARCHAR)+'seconds';
		PRINT'>>--------------'

		SET @start_time=GETDATE();
		PRINT'>> Truncating Table: bronze.crm_sales_details ';
		TRUNCATE TABLE bronze.crm_sales_details;
		PRINT'>> Inserting Data Into: bronze.crm_sales_details';
		BULK INSERT bronze.crm_sales_details
		FROM 'E:\MANIKANT RAJ\PROJECT RESOURCES\sql-data-warehouse-project-main\01_datasets\source_crm\sales_details.csv'
		WITH (
		FIRSTROW =2,
		FIELDTERMINATOR=',',
		TABLOCK
		);
		SELECT * FROM bronze.crm_sales_details;
		SELECT COUNT(*) FROM bronze.crm_sales_details;
		SET @end_time =GETDATE();
		PRINT'>> LOAD Duration: '+ CAST(DATEDIFF(SECOND, @start_time,@end_time) AS NVARCHAR)+'seconds';
		PRINT'>>--------------'

		PRINT'---------------------------------';
		PRINT'loading ERP tables';
		PRINT'---------------------------------';

		SET @start_time=GETDATE();
		PRINT'>> Truncating Table: bronze.erp_cust_az12 ';
		TRUNCATE TABLE bronze.erp_cust_az12;
		PRINT'>> Inserting Data Into: bronze.erp_cust_az12';
		BULK INSERT bronze.erp_cust_az12
		FROM 'E:\MANIKANT RAJ\PROJECT RESOURCES\sql-data-warehouse-project-main\01_datasets\source_erp\cust_az12.csv'
		WITH (
		FIRSTROW =2,
		FIELDTERMINATOR=',',
		TABLOCK
		);
		SELECT * FROM bronze.erp_cust_az12;
		SELECT COUNT(*) FROM bronze.erp_cust_az12;
		SET @end_time =GETDATE();
		PRINT'>> LOAD Duration: '+ CAST(DATEDIFF(SECOND, @start_time,@end_time) AS NVARCHAR)+'seconds';
		PRINT'>>--------------'

		SET @start_time=GETDATE();
		PRINT'>> Truncating Table: bronze.erp_loc_a101 ';
		TRUNCATE TABLE bronze.erp_loc_a101;
		PRINT'>> Inserting Data Into: bronze.erp_loc_a101';
		BULK INSERT bronze.erp_loc_a101
		FROM 'E:\MANIKANT RAJ\PROJECT RESOURCES\sql-data-warehouse-project-main\01_datasets\source_erp\loc_a101.csv'
		WITH (
		FIRSTROW =2,
		FIELDTERMINATOR=',',
		TABLOCK
		);
		SELECT * FROM bronze.erp_loc_a101;
		SELECT COUNT(*) FROM bronze.erp_loc_a101;
		SET @end_time =GETDATE();
		PRINT'>> LOAD Duration: '+ CAST(DATEDIFF(SECOND, @start_time,@end_time) AS NVARCHAR)+'seconds';
		PRINT'>>--------------'

		SET @start_time=GETDATE();
		PRINT'>> Truncating Table: bronze.erp_px_cat_g1v2 ';
		TRUNCATE TABLE bronze.erp_px_cat_g1v2;
		PRINT'>> Inserting Data Into: bronze.erp_px_cat_g1v2';
		BULK INSERT bronze.erp_px_cat_g1v2
		FROM 'E:\MANIKANT RAJ\PROJECT RESOURCES\sql-data-warehouse-project-main\01_datasets\source_erp\px_cat_g1v2.csv'
		WITH (
		FIRSTROW =2,
		FIELDTERMINATOR=',',
		TABLOCK
		);
		SELECT * FROM bronze.erp_px_cat_g1v2;
		SELECT COUNT(*) FROM bronze.erp_px_cat_g1v2;
		SET @end_time =GETDATE();
		PRINT'>> LOAD Duration: '+ CAST(DATEDIFF(SECOND, @start_time,@end_time) AS NVARCHAR)+'seconds';
		PRINT'>>--------------'

		SET @batch_end_time=GETDATE();
		PRINT'--------------------------------';
		PRINT'loading Bronze Layer is Completed ';
		PRINT' -TOTAL DURATION :  '+CAST(DATEDIFF(SECOND, @batch_start_time,@batch_end_time) AS NVARCHAR)+'seconds';
		PRINT'--------------------------------';
	END TRY
	BEGIN CATCH
		PRINT'==========================';
		PRINT'error occcured during LOADING bronze layer ';
		PRINT'Error Message'+ERROR_MESSAGE();
		PRINT'Error Message'+CAST(ERROR_NUMBER() AS NVARCHAR);
		PRINT'==========================';
	END CATCH
END
