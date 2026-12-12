/*
	Full loading tables in DataWarehouse project
	Full load -> truncate tables first (delete all data) then load data into empty tables.

	WARNING: This script will delete all data from the tables.
*/
/*
	bulk insert -> insert all data from file 

	syntax:
		BULK INSERT TableName
		FROM 'FileLocation'
		WITH (
			FIRSTROW = 2,
			FIELDTERMINATOR = ',',
			TABLOCK	<- lock table during dataload
		) 

  Insert absolute file paths to datasets in place of <path> placeholders.
*/
USE DataWarehouse;
GO

CREATE OR ALTER PROCEDURE bronze.load_bronze AS
BEGIN
	DECLARE @start_time DATETIME, @end_time DATETIME;
	DECLARE @bronze_start_time DATETIME, @bronze_end_time DATETIME;


	BEGIN TRY
		PRINT '================================================='
		PRINT '				Loading data ...					'
		PRINT '================================================='
		PRINT ''
		PRINT '-------------------------------------------------'
		PRINT '				Loading CRM Tables ...				'
		PRINT '-------------------------------------------------'

		SET @bronze_start_time = GETDATE();
		SET @start_time = GETDATE();
		PRINT '>> Truncating Table: bronze.crm_cust_info'
		TRUNCATE TABLE bronze.crm_cust_info;
	
		PRINT '>> Inserting Data Into: bronze.crm_cust_info'
		BULK INSERT bronze.crm_cust_info
		FROM '<path>\cust_info.csv'  
		WITH (
			FIRSTROW = 2,
			FIELDTERMINATOR = ',',
			TABLOCK
		);
		SET @end_time = GETDATE();
		PRINT '>> Load duration: ' + CAST(DATEDIFF(second, @start_time, @end_time) AS NVARCHAR) + 's';
		PRINT '---------------------------------------------------------------------------------------'

		SET @start_time = GETDATE();
		PRINT '>> Truncating Table: bronze.crm_prd_info'
		TRUNCATE TABLE bronze.crm_prd_info;

		PRINT '>> Inserting Data Into: bronze.crm_prd_info'
		BULK INSERT bronze.crm_prd_info
		FROM '<path>\prd_info.csv'
		WITH (
			FIRSTROW = 2,
			FIELDTERMINATOR = ',',
			TABLOCK
		);
		SET @end_time = GETDATE();
		PRINT '>> Load duration: ' + CAST(DATEDIFF(second, @start_time, @end_time) AS NVARCHAR) + 's';
		PRINT '---------------------------------------------------------------------------------------'

		SET @start_time = GETDATE();
		PRINT '>> Truncating Table: bronze.crm_sales_details'
		TRUNCATE TABLE bronze.crm_sales_details;

		PRINT '>> Inserting Data Into: bronze.crm_sales_details'
		BULK INSERT bronze.crm_sales_details
		FROM '<path>\sales_details.csv'
		WITH (
			FIRSTROW = 2,
			FIELDTERMINATOR = ',',
			TABLOCK
		);
		SET @end_time = GETDATE();
		PRINT '>> Load duration: ' + CAST(DATEDIFF(second, @start_time, @end_time) AS NVARCHAR) + 's';
		PRINT '---------------------------------------------------------------------------------------'

		PRINT ''
 		PRINT '-------------------------------------------------'
		PRINT '				Loading ERP Tables ...				'
		PRINT '-------------------------------------------------'

		SET @start_time = GETDATE();
		PRINT '>> Truncating Table: bronze.erp_cust_az12'
		TRUNCATE TABLE bronze.erp_cust_az12;

		PRINT '>> Inserting Data Into: bronze.erp_cust_az12'
		BULK INSERT bronze.erp_cust_az12
		FROM '<path>\CUST_AZ12.csv'
		WITH (
			FIRSTROW = 2,
			FIELDTERMINATOR = ',',
			TABLOCK
		);
		SET @end_time = GETDATE();
		PRINT '>> Load duration: ' + CAST(DATEDIFF(second, @start_time, @end_time) AS NVARCHAR) + 's';
		PRINT '---------------------------------------------------------------------------------------'

		SET @start_time = GETDATE();
		PRINT '>> Truncating Table: bronze.erp_loc_a101'
		TRUNCATE TABLE bronze.erp_loc_a101;

		PRINT '>> Inserting Data Into: bronze.erp_loc_a101'
		BULK INSERT bronze.erp_loc_a101
		FROM '<path>\LOC_A101.csv'
		WITH (
			FIRSTROW = 2,
			FIELDTERMINATOR = ',',
			TABLOCK
		);
		SET @end_time = GETDATE();
		PRINT '>> Load duration: ' + CAST(DATEDIFF(second, @start_time, @end_time) AS NVARCHAR) + 's';
		PRINT '---------------------------------------------------------------------------------------'
		
		SET @start_time = GETDATE();
 		PRINT '>> Truncating Table: bronze.erp_px_cat_g1v2'
		TRUNCATE TABLE bronze.erp_px_cat_g1v2;

		PRINT '>> Inserting Data Into: bronze.erp_px_cat_g1v2'
		BULK INSERT bronze.erp_px_cat_g1v2
		FROM '<path>\PX_CAT_G1V2.csv'
		WITH (
			FIRSTROW = 2,
			FIELDTERMINATOR = ',',
			TABLOCK
		);
		SET @end_time = GETDATE();
		PRINT '>> Load duration: ' + CAST(DATEDIFF(second, @start_time, @end_time) AS NVARCHAR) + 's';
		PRINT '---------------------------------------------------------------------------------------'
		SET @bronze_end_time = GETDATE();
		PRINT ''
		PRINT 'Finished loading'
		PRINT '>> Bronze Layer Duration: ' + CAST(DATEDIFF(second, @bronze_start_time, @bronze_end_time) AS NVARCHAR) + 's';
	END TRY
	BEGIN CATCH
		PRINT '========================================='
		PRINT ' ERROR During loading the data '
		PRINT '========================================='
		PRINT ''
		PRINT 'Error Message: ' + ERROR_MESSAGE();
		PRINT 'Error Code: ' + CAST(ERROR_NUMBER() AS NVARCHAR);
		PRINT 'Error State ' + CAST(ERROR_STATE() AS NVARCHAR);
	END CATCH
END;
GO

EXEC bronze.load_bronze;
GO

-- simple check if full load works
SELECT COUNT(*) as [CountRows] FROM bronze.crm_cust_info
UNION ALL
SELECT COUNT(*) as [CountRows] FROM bronze.crm_prd_info
UNION ALL
SELECT COUNT(*) as [CountRows] FROM bronze.crm_sales_details
UNION ALL
SELECT COUNT(*) as [CountRows] FROM bronze.erp_cust_az12
UNION ALL
SELECT COUNT(*) as [CountRows] FROM bronze.erp_loc_a101
UNION ALL
SELECT COUNT(*) as [CountRows] FROM bronze.erp_px_cat_g1v2
