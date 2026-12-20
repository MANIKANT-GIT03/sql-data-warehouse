-- =============================================
-- GOLD LAYER: DIMENSIONS AND FACT TABLES
-- =============================================
-- This script creates the Gold layer views following the Star Schema
-- architecture. It includes customer and product dimension views
-- along with a sales fact view.
--
-- The views integrate cleaned data from the Silver layer to provide
-- business-ready data for analytical reporting and decision-making.
--
-- Tables/Views Created:
-- 1. gold.dim_customers - Customer dimension
-- 2. gold.dim_products  - Product dimension
-- 3. gold.facts_sales   - Sales fact view
-- =============================================

USE DataWarehouse;
GO

-- =============================================
-- CREATE CUSTOMER DIMENSION
-- =============================================

CREATE OR ALTER VIEW gold.dim_customers AS
SELECT
	ROW_NUMBER() OVER (ORDER BY cst_id) AS customer_key,
	ci.cst_id AS customer_id,
	ci.cst_key AS customer_number,
	ci.cst_firstname AS first_name,
	ci.cst_lastname AS last_name,
	ci.cst_marital_status AS maritial_status,
	CASE WHEN ci.cst_gndr != 'n/a' THEN ci.cst_gndr -- CRM is the master for grnder info
		 ELSE COALESCE( ca.gen ,'n/a')
	END AS gender,
	ci.cst_create_date AS creat_date,
	ca.bdate AS birth_date,
	la.cntry AS country
FROM silver.crm_cust_info  ci
LEFT JOIN silver.erp_cust_az12 ca
ON ci.cst_key=ca.cid
LEFT JOIN silver.erp_loc_a101 la
ON ci.cst_key=la.cid 
GO

-- =============================================
-- CREATE PRODUCT DIMENSION
-- =============================================

CREATE OR ALTER VIEW gold.dim_products AS
SELECT 
	ROW_NUMBER () OVER(ORDER BY pn.prd_start_dt,pn.prd_key) AS product_key,
	pn.prd_id AS product_id,
	pn.prd_key AS product_number,
	pn.prd_nm AS product_name,
	pn.cat_id AS category_id,
	pc.cat AS category,
	pc.subcat AS subcategory,
	pc.maintenance,
	pn.prd_cost AS cost,
	pn.prd_line AS product_line,
	pn.prd_start_dt AS start_date
FROM silver.crm_prd_info pn
LEFT JOIN silver.erp_px_cat_g1v2 pc
ON pn.cat_id = pc.id
WHERE prd_end_dt IS NULL ;
GO
-- FILTER OUT ALL HISTORICAL DATA
-- dont need end date as it is always null

-- =============================================
-- CREATE FACTS TABLE SALES
-- =============================================

CREATE OR ALTER VIEW gold.facts_sales AS
SELECT
sd.sls_ord_num AS order_number,
pr.product_key,
cu.customer_key,
sd.sls_order_dt AS order_date,
sd.sls_ship_dt AS shipping_date,
sd.sls_due_dt AS due_date,
sd.sls_sales AS sales_amount,
sd.sls_quantity AS quantity,
sd.sls_price AS price
FROM silver.crm_sales_details sd
LEFT JOIN gold.dim_products pr
ON sd.sls_prd_key= pr.product_number
LEFT JOIN gold.dim_customers cu
ON sd.sls_cust_id=cu.customer_id;
GO
