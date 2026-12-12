/*
	Script initializing Database 'DataWarehouse' and appropriate schemas for this project.

	WARNING:
		Running this script will drop current DataWarehouse database and all its data.
*/

USE master;
GO

-- Create Database

IF EXISTS (SELECT 1 FROM sys.databases WHERE name = 'DataWarehouse')
BEGIN
	ALTER DATABASE DataWarehouse SET SINGLE_USER WITH ROLLBACK IMMEDIATE;
	DROP DATABASE DataWarehouse;
END;
GO

CREATE DATABASE DataWarehouse;
GO

USE DataWarehouse;
GO

/*
	Creating schemas

	GO -> separates batches when working with multiple sql statements
*/

CREATE SCHEMA bronze;
GO

CREATE SCHEMA silver;
GO

CREATE SCHEMA gold;
GO
