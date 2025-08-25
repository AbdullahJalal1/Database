-- Create table
CREATE TABLE Customers_6 (
    Name VARCHAR(50),
    Email VARCHAR(100),
    Phone VARCHAR(20),
    Course VARCHAR(100)
);

-- Insert sample data
INSERT INTO Customers_6 VALUES 
('Abdullah', 'abdullahjalal535.com', '+923340322777', 'Database System'),
('Affan', 'affanali@gmail.com', '+923340322555', 'Data Structures');

-- Query using string functions
SELECT * from Customers_6

DROP TABLE IF EXISTS Products;
DROP VIEW IF EXISTS AvailableProducts;
DROP PROCEDURE IF EXISTS GetProductsByCategory;
DROP FUNCTION IF EXISTS GetTotalPrice;

CREATE TABLE Products (
    ProductName VARCHAR(100),
    Category VARCHAR(50),
    Price DECIMAL(10, 2),
    IsAvailable BIT
);

INSERT INTO Products VALUES 
('Laptop', 'Electronics', 1000.00, 1),
('Smartphone', 'Electronics', 700.00, 1),
('Desk Chair', 'Furniture', 150.00, 0);

CREATE VIEW AvailableProducts AS
SELECT ProductName, Price
FROM Products
WHERE IsAvailable = 1;

CREATE PROCEDURE GetProductsByCategory @Category VARCHAR(50)
AS
BEGIN
    SELECT * FROM Products WHERE Category = @Category;
END;

CREATE FUNCTION GetTotalPrice (
    @Price DECIMAL(10, 2)
)
RETURNS DECIMAL(10, 2)
AS
BEGIN
    RETURN @Price * 1.1
END;

SELECT * FROM AvailableProducts;
EXEC GetProductsByCategory 'Electronics';
SELECT dbo.GetTotalPrice(Price) AS TotalPrice FROM Products;

DROP FUNCTION IF EXISTS GetSalaryBreakdown;

CREATE FUNCTION GetSalaryBreakdown (
    @NetSalary DECIMAL(10, 2),
    @HouseRentPercent DECIMAL(5, 2),
    @TravelAllowancePercent DECIMAL(5, 2)
)
RETURNS TABLE
AS
RETURN
(
    SELECT
        @NetSalary AS NetSalary,
        (@NetSalary * @HouseRentPercent / 100) AS HouseRent,
        (@NetSalary * @TravelAllowancePercent / 100) AS TravelAllowance,
        (@NetSalary - (@NetSalary * @HouseRentPercent / 100) - (@NetSalary * @TravelAllowancePercent / 100)) AS BasicSalary,
        (@NetSalary + (@NetSalary * 0.10)) AS IncrementedSalary
);

SELECT * FROM dbo.GetSalaryBreakdown(5000, 12, 9);

DROP FUNCTION IF EXISTS CalculateLeaveEncashment;

CREATE FUNCTION CalculateLeaveEncashment (
    @TotalLeaves INT,
    @AvailedLeaves INT,
    @LeaveAmount DECIMAL(10, 2),
    @BasicSalary DECIMAL(10, 2)
)
RETURNS TABLE
AS
RETURN
(
    SELECT
        @TotalLeaves AS TotalLeaves,
        @AvailedLeaves AS AvailedLeaves,
        (@TotalLeaves - @AvailedLeaves) AS RemainingLeaves,
        ((@TotalLeaves - @AvailedLeaves) * @LeaveAmount) AS LeaveEncashment,
        (@BasicSalary * 12) + ((@TotalLeaves - @AvailedLeaves) * @LeaveAmount) AS AnnualPackage
);
SELECT * 
FROM dbo.CalculateLeaveEncashment(15, 5, 1000, 30000);

CREATE TABLE StudentMarks (
    StudentID INT,
    Subject VARCHAR(100),
    MarksObtained INT,
    MaxMarks INT
);

INSERT INTO StudentMarks (StudentID, Subject, MarksObtained, MaxMarks)
VALUES 
(1, 'Math', 85, 100),
(1, 'Science', 90, 100),
(1, 'English', 88, 100),
(2, 'Math', 75, 100),
(2, 'Science', 80, 100),
(2, 'English', 78, 100);

CREATE FUNCTION GetStudentMarksDetails()
RETURNS TABLE
AS
RETURN
(
    SELECT 
        StudentID,
        SUM(MarksObtained) AS TotalMarks,
        SUM(MaxMarks) AS TotalMaxMarks,
        CAST(SUM(MarksObtained) AS FLOAT) / SUM(MaxMarks) * 100 AS Percentage
    FROM StudentMarks
    GROUP BY StudentID
);

SELECT * 
FROM dbo.GetStudentMarksDetails();

-- Create Projects table
CREATE TABLE Projects (
    Project_ID INT PRIMARY KEY,
    Project_Name VARCHAR(100),
    Project_Start_Date DATE,
    Project_End_Date DATE
);

-- Insert sample projects with duration-based end dates
INSERT INTO Projects (Project_ID, Project_Name, Project_Start_Date, Project_End_Date)
VALUES 
(1, 'Website Development', GETDATE(), DATEADD(MONTH, 3, GETDATE())), -- 3 months
(2, 'Mobile App Launch', GETDATE(), DATEADD(YEAR, 1, GETDATE())),     -- 1 year
(3, 'Data Migration', GETDATE(), DATEADD(MONTH, 6, GETDATE()));       -- 6 months

-- View the inserted data
SELECT * FROM Projects;

CREATE FUNCTION AddNumbers (
    @Num1 INT,
    @Num2 INT
)
RETURNS INT
AS
BEGIN
    RETURN @Num1 + @Num2;
END;

SELECT dbo.AddNumbers(10, 20) AS Result;

-- 1. Create the Employee table if it doesn't exist
IF OBJECT_ID('Employee', 'U') IS NULL
BEGIN
    CREATE TABLE Employee (
        EmployeeID INT PRIMARY KEY,
        Name VARCHAR(100)
    );

    INSERT INTO Employee (EmployeeID, Name) VALUES 
    (1, 'John Doe'),
    (2, 'Jane Smith');
END

IF COL_LENGTH('Employee', 'DateOfJoining') IS NULL
BEGIN
    ALTER TABLE Employee
    ADD DateOfJoining DATE;
END

UPDATE Employee SET DateOfJoining = '2017-05-10' WHERE EmployeeID = 1;
UPDATE Employee SET DateOfJoining = '2020-01-15' WHERE EmployeeID = 2;

SELECT 
    EmployeeID,
    Name,
    DateOfJoining,
    DATEDIFF(YEAR, DateOfJoining, GETDATE()) AS YearsOfExperience,
    YEAR(DateOfJoining) AS YearOfJoining
FROM Employee;





