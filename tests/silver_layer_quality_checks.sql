--quality checks for silver layer:
-- silver.crm_cust_info
USE DataWarehouse;
GO

SELECT * FROM silver.crm_cust_info;

-- Check for nulls or duplicates in primary key
-- expactation: no result

-- Nulls
SELECT
	*
FROM silver.crm_cust_info
WHERE cst_id IS NULL OR cst_key IS NULL;

-- Primary Key Duplicates
--SELECT
--	*
--FROM (
--	SELECT
--		*,
--		COUNT(*) OVER (PARTITION BY cst_id) as RecCount
--	FROM silver.crm_cust_info
--) sub
--WHERE RecCount > 1;
SELECT
	cst_id,
	COUNT(*) AS RecordCount
FROM silver.crm_cust_info
GROUP BY cst_id
HAVING COUNT(*) > 1;

-- picking the lastest data
SELECT
	*
FROM
(
	SELECT
		*,
		ROW_NUMBER() OVER (PARTITION BY cst_id ORDER BY cst_create_date DESC) AS [CstRank]
	FROM silver.crm_cust_info
) sub
WHERE CstRank > 1;

-- check for unwanted spaces
SELECT
	cst_firstname
FROM silver.crm_cust_info
WHERE cst_firstname != TRIM(cst_firstname)


-- checking silver.crm_prd_info

SELECT * FROM silver.crm_prd_info

-- check for nulls and duplicates in pk
SELECT
	prd_id,
	COUNT(*) AS RecCount
FROM silver.crm_prd_info
GROUP BY prd_id
HAVING COUNT(*) > 1 OR prd_id IS NULL;


-- check for unwanted spaces
SELECT
	prd_nm
FROM silver.crm_prd_info
WHERE prd_nm != TRIM(prd_nm);

-- check for nulls or negative numbers in price
-- expectation: no result
SELECT
	prd_cost
FROM silver.crm_prd_info
WHERE prd_cost IS NULL OR prd_cost < 0;

-- prd line
SELECT DISTINCT
	prd_line
FROM silver.crm_prd_info

-- check for invalid date orders
SELECT * FROM silver.crm_prd_info WHERE prd_start_dt > prd_end_dt;

-- checking silver.crm_sales_details
-- check for invalid dates - time frame
SELECT
	sls_order_dt
FROM silver.crm_sales_details
WHERE sls_order_dt < '1900-01-01' OR sls_order_dt > '2027-01-01';

-- check for invalid dates: order date > ship_date or ship_date > due date
SELECT
	*
FROM silver.crm_sales_details
WHERE sls_order_dt > sls_ship_dt OR sls_ship_dt > sls_due_dt OR sls_order_dt > sls_due_dt;

-- checking sales, qunatinty, price
-- sales = quantity * price
-- values can not be null, zero or negative

-- check negatives, null and zeros and calculations
SELECT
	sls_sales,
	sls_quantity,
	sls_price
FROM silver.crm_sales_details
WHERE sls_sales IS NULL OR sls_sales <= 0 OR 
	  sls_sales != sls_quantity * sls_price OR
	  sls_quantity <= 0 OR sls_quantity IS NULL OR
	  sls_price <= 0 OR sls_price IS NULL;

SELECT * FROM silver.crm_sales_details;

-- checking silver.erp_cust_az12

-- cleaning cid 
	cid,
	bdate,
	gen
FROM silver.erp_cust_az12
WHERE cid LIKE 'NAS%';

-- invalid bdate
SELECT DISTINCT
	bdate
FROM silver.erp_cust_az12
WHERE bdate < '1924-01-01' OR bdate > GETDATE();

-- checking gender values
SELECT DISTINCT
	gen
FROM silver.erp_cust_az12;


-- checking silver.erp_loc_a101

SELECT
	cid,
	cntry
FROM silver.erp_loc_a101;

-- removing dashes from  cid
SELECT
	cid
FROM silver.erp_loc_a101
WHERE cid LIKE '%-%';

-- nulls, abbreviations mixed with real country names
SELECT DISTINCT
	cntry
FROM silver.erp_loc_a101


-- checking silver.erp_px_cat_g1v2
SELECT
	id
FROM bronze.erp_px_cat_g1v2
WHERE id != TRIM(id)

SELECT
	cat
FROM bronze.erp_px_cat_g1v2
WHERE cat != TRIM(cat)

SELECT
	subcat
FROM bronze.erp_px_cat_g1v2
WHERE subcat != TRIM(subcat)

SELECT
	maintenance
FROM bronze.erp_px_cat_g1v2
WHERE maintenance != TRIM(maintenance)

-- data standarization & Consistency
SELECT DISTINCT
	cat
FROM bronze.erp_px_cat_g1v2

SELECT DISTINCT
	subcat
FROM bronze.erp_px_cat_g1v2

SELECT DISTINCT
	maintenance
FROM bronze.erp_px_cat_g1v2
