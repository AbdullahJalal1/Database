CREATE LOGIN UserXAlpha WITH PASSWORD = 'Abdullah123!';
GO

CREATE DATABASE SampleDB_X;
GO

USE SampleDB_X;
GO

CREATE USER UserXAlpha FOR LOGIN UserXAlpha;
GO

CREATE ROLE [DataOpsJunior];
GO

ALTER ROLE [DataOpsJunior] ADD MEMBER UserXAlpha;
GO

GRANT SELECT, INSERT, UPDATE, DELETE, ALTER, EXECUTE, CREATE TABLE TO [DataOpsJunior];
GO

EXECUTE AS USER = 'UserXAlpha';

CREATE TABLE StaffRecords (
    StaffID INT PRIMARY KEY,
    FullName VARCHAR(100),
    MonthlyPay INT
);

INSERT INTO StaffRecords VALUES (101, 'Ayaan Malik', 45000);

SELECT * FROM StaffRecords;
REVERT;
GO

REVOKE UPDATE ON StaffRecords TO [DataOpsJunior];
GO

EXECUTE AS USER = 'UserXAlpha';
BEGIN TRY
    UPDATE StaffRecords SET MonthlyPay = 47000 WHERE StaffID = 101;
END TRY
BEGIN CATCH
    PRINT 'Update failed due to permission restriction.';
END CATCH
REVERT;
GO


CREATE TABLE BankLedger (
    AccountID INT PRIMARY KEY,
    HolderName VARCHAR(100),
    AccNumber VARCHAR(25),
    CurrentBalance INT
);
INSERT INTO BankLedger VALUES (1, 'Sara Iqbal', 'ACX101', 15000);
INSERT INTO BankLedger VALUES (2, 'Ahmed Raza', 'ACX102', 12000);
INSERT INTO BankLedger VALUES (3, 'Fatima Noor', 'ACX103', 20000);
GO
BEGIN TRANSACTION;
SAVE TRANSACTION BeforeDebit;
UPDATE BankLedger SET CurrentBalance = CurrentBalance - 4000 WHERE AccountID = 1;

SAVE TRANSACTION BeforeCredit;

BEGIN TRY
    UPDATE BankLedger SET CurrentBalance = CurrentBalance + 4000 WHERE AccountID = 99;
END TRY
BEGIN CATCH
    ROLLBACK TRANSACTION BeforeDebit;
    PRINT 'Error: Rollback to BeforeDebit due to invalid AccountID.';
END CATCH;
BEGIN TRY
    UPDATE BankLedger SET CurrentBalance = CurrentBalance + 4000 WHERE AccountID = 3;
END TRY
BEGIN CATCH
    ROLLBACK TRANSACTION BeforeDebit;
    PRINT 'Unexpected error on valid credit. Rolled back.';
END CATCH;
SELECT * FROM BankLedger;
COMMIT TRANSACTION;
GO
