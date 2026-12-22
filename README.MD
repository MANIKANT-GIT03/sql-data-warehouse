# SQL Data Warehouse Project

A SQL Server-based data warehouse built using the Medallion Architecture, implementing an end-to-end ETL pipeline to integrate, clean, transform, and organize CRM and ERP data for analytical reporting.

This project demonstrates the development of a data warehouse from scratch, covering database initialization, data ingestion, data quality handling, transformation workflows, and dimensional modeling using a Star Schema.

## 📦 Tech Stack

| Category | Technology |
|---|---|
| Database | Microsoft SQL Server Express |
| Database Management | SQL Server Management Studio (SSMS) |
| Query Language | T-SQL |
| Data Ingestion | BULK INSERT |
| ETL | SQL Server Stored Procedures |
| Data Architecture | Medallion Architecture |
| Data Modeling | Star Schema |
| Data Sources | CRM and ERP CSV files |

## 🏗 Architecture

The project follows the **Medallion Architecture**, separating the data warehouse into three layers: Bronze, Silver, and Gold.

### Data Flow

```text
       CRM CSV Files       ERP CSV Files
              \              /
               \            /
                ▼          ▼
             BRONZE LAYER
          (Raw Data Ingestion)
                   |
                   ▼
             SILVER LAYER
       (Cleaning & Transformation)
                   |
                   ▼
              GOLD LAYER
          (Analytical Modeling)
                   |
                   ▼
             Star Schema
                   |
                   ▼
          Analytical Reporting
```

### 1. Bronze Layer

The Bronze layer stores raw data ingested from CRM and ERP source files.

- Loads CSV data using SQL Server `BULK INSERT`.
- Maintains source-level data before transformation.
- Uses `TRUNCATE` and reload operations for full-refresh ingestion.
- Organizes raw data into separate CRM and ERP tables.

**Tables:**

| CRM | ERP |
|---|---|
| crm_cust_info | erp_cust_az12 |
| crm_prd_info | erp_loc_a101 |
| crm_sales_details | erp_px_cat_g1v2 |

### 2. Silver Layer

The Silver layer cleans, standardizes, and transforms the raw Bronze data.

Key operations include:

- Removing duplicate customer records using `ROW_NUMBER()`.
- Handling NULL values and invalid records.
- Trimming unnecessary whitespace.
- Standardizing customer names, marital status, and gender.
- Transforming product information and deriving product end dates using `LEAD()`.
- Converting sales date values into proper date formats.
- Correcting sales-related values and handling invalid pricing data.
- Standardizing ERP customer keys, countries, and gender values.

The objective is to produce consistent, reliable data for analytical use.

### 3. Gold Layer

The Gold layer contains business-ready analytical views built from the transformed Silver data.

It follows a **Star Schema** with the following objects:

| Object | Description |
|---|---|
| `gold.dim_customers` | Customer dimension |
| `gold.dim_products` | Product dimension |
| `gold.facts_sales` | Sales fact view |

**Key implementation details:**

- Uses `ROW_NUMBER()` to generate surrogate keys for dimensions.
- Integrates CRM and ERP data through SQL joins.
- Organizes customer and product attributes into dimension views.
- Combines sales transactions with relevant customer and product information.
- Provides a structured dataset for analytical queries and reporting.

## ⚙️ Getting Started

### Prerequisites

Install the following:

- Microsoft SQL Server Express
- SQL Server Management Studio (SSMS)
- Git
- CRM and ERP source CSV datasets

### 1. Clone the Repository

```bash
git clone <your-repository-url>
```

Navigate into the project directory:

```bash
cd <repository-name>
```

### 2. Prepare the Source Datasets

Place the CRM and ERP CSV files in their respective directories.

```text
01_datasets/
├── source_crm/
│   ├── cust_info.csv
│   ├── prd_info.csv
│   └── sales_details.csv
│
└── source_erp/
    ├── CUST_AZ12.csv
    ├── LOC_A101.csv
    └── PX_CAT_G1V2.csv
```

### 3. Configure File Paths

Before executing the ingestion scripts, update the file paths in the `BULK INSERT` statements inside the Bronze loading procedure.

Make sure the SQL Server Database Engine service account has permission to access the dataset directory.

### 4. Execute SQL Scripts

Open the SQL scripts in SQL Server Management Studio and execute them in the following order:

1. Database and Schema Initialization
2. Bronze Layer - Table Creation
3. Silver Layer - Table Creation
4. Gold Layer - Analytical Views
5. Bronze Layer - Data Loading Procedure
6. Silver Layer - Data Transformation Procedure

Execute the Bronze loading procedure:

```sql
EXEC bronze.load_bronze;
```

Then execute the Silver transformation procedure:

```sql
EXEC silver.load_silver;
```

After the loading and transformation processes complete, the Gold views can be queried directly.

**Note:** Execute the scripts in the correct dependency order and ensure the source file paths are configured before running the loading procedures.

## ✨ Key Features

- **Three-Layer Data Architecture:** Implements Bronze, Silver, and Gold layers to separate raw, transformed, and analytical data.
- **Automated Data Loading:** Uses stored procedures to manage data ingestion and transformation.
- **Bulk Data Ingestion:** Loads multiple CRM and ERP CSV datasets using SQL Server `BULK INSERT`.
- **Data Quality Handling:** Implements deduplication, NULL handling, trimming, and standardization.
- **Advanced SQL Transformations:** Uses window functions, CTEs, CASE expressions, and date conversion operations.
- **CRM and ERP Integration:** Combines data from multiple source systems.
- **Dimensional Modeling:** Implements a Star Schema with customer and product dimensions and a sales fact view.
- **Execution Logging:** Includes batch-level and table-level loading duration information in the Bronze loading process.

## 🔍 Interesting SQL Implementations

Some SQL concepts and techniques used throughout the project include:

| SQL Concept | Application |
|---|---|
| `BULK INSERT` | Loading CSV source data |
| `ROW_NUMBER()` | Customer deduplication and surrogate key generation |
| `LEAD()` | Deriving product validity end dates |
| `CTE` | Structuring transformation queries |
| `CASE` | Standardizing categorical values |
| `TRIM()` | Cleaning text columns |
| `CAST()` / `CONVERT()` | Data type and date conversions |
| `JOIN` | Integrating CRM and ERP datasets |
| Stored Procedures | Managing ETL execution |
| SQL Views | Creating analytical dimension and fact datasets |

### Example: Customer Deduplication

The Silver layer uses `ROW_NUMBER()` to identify the latest record for each customer.

```sql
ROW_NUMBER() OVER (
    PARTITION BY cst_id
    ORDER BY cst_create_date DESC
) AS flag_last
```

Records are filtered using `flag_last = 1` to retain the latest customer record.

### Example: Surrogate Key Generation

The Gold dimension views generate surrogate keys using:

```sql
ROW_NUMBER() OVER (
    ORDER BY cst_id
) AS customer_key
```

This provides a sequential key for analytical dimensional modeling.

## 📊 Analytical Data Model

The Gold layer follows a Star Schema design.

```text
             dim_customers
                   |
                   |
                   ▼
              facts_sales
                   ▲
                   |
                   |
              dim_products
```

- **Customer Dimension:** Contains customer identifiers and descriptive attributes.
- **Product Dimension:** Contains product identifiers, names, categories, and related attributes.
- **Sales Fact:** Combines sales transaction details with customer and product dimensions.

These views provide a structured foundation for analytical queries and reporting.

## 💭 Development Approach

The project focuses on understanding and implementing the fundamental concepts of data engineering using SQL Server.

The main engineering principles demonstrated are:

- Separation of data ingestion, transformation, and presentation layers.
- Reusable ETL logic through stored procedures.
- Data cleaning before analytical consumption.
- Integration of multiple source systems.
- Dimensional modeling for analytical workloads.
- Use of SQL features to handle real-world data quality challenges.

## 🚀 Future Improvements

Potential extensions to the project include:

- Implement incremental data loading instead of full-refresh loading.
- Introduce ETL error handling and rejected-record logging.
- Implement persistent surrogate keys.
- Add data quality validation and reconciliation checks.
- Connect the Gold layer to Power BI for interactive dashboards.
- Introduce automated ETL scheduling.

## 👨‍💻 Author

**Manikant Raj**

[GitHub Profile](https://github.com/MANIKANT-GIT03)

---

*Built as a hands-on Data Engineering project to explore SQL Server, ETL pipelines, data warehouse architecture, and dimensional modeling.*
