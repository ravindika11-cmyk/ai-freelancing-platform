-- Delete the whole database so you can rebuild it from script 01.

USE master;
GO

IF DB_ID('AIFreelanceDB') IS NOT NULL
BEGIN
    ALTER DATABASE AIFreelanceDB SET SINGLE_USER WITH ROLLBACK IMMEDIATE;
    DROP DATABASE AIFreelanceDB;
END
GO