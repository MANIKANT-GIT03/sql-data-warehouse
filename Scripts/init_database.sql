/*
=============================================================
Database and Schema Initialization
=============================================================
Script Purpose:
    This script initializes a database called 'DataWarehouse'.
    It first checks whether the database already exists.
    If found, the existing database is deleted and a fresh one
    is created.

    After creating the database, three schemas are added:
    'bronze', 'silver', and 'gold', representing the different
    layers of the data warehouse.

WARNING:
    Executing this script will permanently delete the existing
    'DataWarehouse' database, including all its tables and data,
    before creating a new one.

    Make sure you have a backup of any important data before
    running this script.
=============================================================
*/


USE master;
GO

--Drop and recreate the 'Datawarehouse' database
IF EXISTS (SELECT 1 FROM sys.databases WHERE name='DataWarehouse')
BEGIN
    ALTER DATABASE DataWarehouse SET SINGLE_USER WITH ROLLBACK IMMEDIATE;
    DROP DATABASE DataWarehouse;
END;
GO

-- Create the 'DataWarehouse' database
CREATE DATABASE DataWarehouse;
GO

USE DataWarehouse;
GO

CREATE SCHEMA bronze;
GO
CREATE SCHEMA silver;
GO
CREATE SCHEMA gold;
GO

