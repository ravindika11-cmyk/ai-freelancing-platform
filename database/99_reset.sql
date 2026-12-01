-- 99: Delete the whole database so you can rebuild it from script 01.
-- WARNING: this deletes all data. Only run it on your own machine.
USE master;
GO

IF DB_ID('AIFreelanceDB') IS NOT NULL
BEGIN
    ALTER DATABASE AIFreelanceDB SET SINGLE_USER WITH ROLLBACK IMMEDIATE;
    DROP DATABASE AIFreelanceDB;
END
GO