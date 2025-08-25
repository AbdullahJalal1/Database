
---------------------------------------------------------------------------Task 7----------------------------------------------------------------------------------------
CREATE TABLE students_3 (
    student_id INT PRIMARY KEY,
    student_name VARCHAR(100),
    gpa DECIMAL(3, 2)
);


INSERT INTO students_3 (student_id, student_name, gpa)
VALUES 
(1, 'Abdullah', 3.5),
(2, 'Mussab', 2.9),
(3, 'Hashir', 3.2);
GO

CREATE FUNCTION GetTopStudents_2()
RETURNS TABLE
AS
RETURN
(
    SELECT student_id, student_name, gpa
    FROM students_2
    WHERE gpa >= 3.0
);
GO

SELECT * FROM GetTopStudents_2();


------------------------------------------------------------------------Task 6--------------------------------------------------------------
CREATE TABLE Customers_info (
    CustomerID INT PRIMARY KEY,
    FirstName VARCHAR(100),
    LastName VARCHAR(100)
);

-- Create the Orders table
CREATE TABLE Orders (
    OrderID INT PRIMARY KEY,
    CustomerID INT,
    OrderDate DATETIME,
    FOREIGN KEY (CustomerID) REFERENCES Customers_info(CustomerID)
);
-- Insert sample data into the Customers table
INSERT INTO Customers_info (CustomerID, FirstName, LastName)
VALUES
(1, 'Abdullah', 'Jalal'),
(2, 'Mussab', 'Kaleem'),
(3, 'Hashir', 'Jawed');

-- Insert sample data into the Orders table
INSERT INTO Orders (OrderID, CustomerID, OrderDate)
VALUES
(101, 1, '2025-01-10'),
(102, 2, '2025-02-15');

-- Query to list customers who have placed orders

SELECT CustomerID, FirstName, LastName
FROM Customers_info c
WHERE EXISTS (
    SELECT 1
    FROM Orders o
    WHERE o.CustomerID = c.CustomerID
);
--------------------------------------------------------------Task 5----------------------------------------------------------
-- Create Customers table
CREATE TABLE Customersq (
    CustomerID INT PRIMARY KEY,
    FirstName VARCHAR(100),
    LastName VARCHAR(100)
);

-- Create Orders table
CREATE TABLE Orders (
    OrderID INT PRIMARY KEY,
    CustomerID INT,
    OrderDate DATE,
    FOREIGN KEY (CustomerID) REFERENCES Customersq(CustomerID)
);

-- Create Products table
CREATE TABLE Productsq (
    ProductID INT PRIMARY KEY,
    ProductName VARCHAR(100),
    Price DECIMAL(10, 2)
);

-- Create OrderDetails table
CREATE TABLE OrderDetails (
    OrderID INT,
    ProductID INT,
    Quantity INT,
    FOREIGN KEY (OrderID) REFERENCES Orders(OrderID),
    FOREIGN KEY (ProductID) REFERENCES Productsq(ProductID)
);

-- Insert data into Customers
INSERT INTO Customersq VALUES 
(1, 'Alice', 'Smith'),
(2, 'Bob', 'Johnson'),
(3, 'Carol', 'Williams'),
(4, 'David', 'Brown');

-- Insert data into Orders
INSERT INTO Orders VALUES 
(101, 1, '2024-01-10'),
(102, 2, '2024-01-15');

-- Insert data into Products
INSERT INTO Productsq VALUES 
(201, 'Laptop', 1200.00),
(202, 'Mouse', 25.00),
(203, 'Keyboard', 45.00),
(204, 'Monitor', 300.00);

-- Insert data into OrderDetails
INSERT INTO OrderDetails VALUES 
(101, 201, 1),
(102, 202, 2);

----------------------------------------------------------
-- Query using IN
SELECT CustomerID, FirstName, LastName
FROM Customersq
WHERE CustomerID IN (SELECT CustomerID FROM Orders);
-- 🔹 Output:
-- 1 Alice Smith
-- 2 Bob Johnson

----------------------------------------------------------
-- Query using EXISTS
SELECT CustomerID, FirstName, LastName
FROM Customersq c
WHERE EXISTS (
    SELECT 1 FROM Orders o WHERE o.CustomerID = c.CustomerID
);
-- 🔹 Output (same as above):
-- 1 Alice Smith
-- 2 Bob Johnson

----------------------------------------------------------
-- Query using ANY
SELECT ProductID, ProductName, Price
FROM Productsq
WHERE Price > ANY (
    SELECT Price FROM Productsq WHERE ProductID IN (SELECT ProductID FROM OrderDetails)
);
-- 🔹 Subquery returns: 1200.00, 25.00
-- So we get products priced above 25.00 → Output:
-- 201 Laptop     1200.00
-- 203 Keyboard     45.00
-- 204 Monitor     300.00

----------------------------------------------------------
-- Query using NOT EXISTS
SELECT CustomerID, FirstName, LastName
FROM Customersq c
WHERE NOT EXISTS (
    SELECT 1 FROM Orders o WHERE o.CustomerID = c.CustomerID
);
-- 🔹 Output:
-- 3 Carol Williams
-- 4 David Brown


--------------------------------------------------------------Task 4------------------------------------------------------------

-- Create a new database
CREATE DATABASE ProductDB_Unique;
GO

-- Use the new database
USE ProductDB_Unique;
GO

-- Create the products table
CREATE TABLE products_u (
    product_id INT PRIMARY KEY,
    product_name VARCHAR(100),
    pro_quantity INT,
    unit_price DECIMAL(10, 2)
);
GO

-- Create the products_log table
CREATE TABLE products_log_u (
    product_id INT,
    pro_quantity INT,
    date DATETIME,
    action VARCHAR(20)
);
GO

-- Create the UPDATE trigger
CREATE TRIGGER trg_UpdateProductLog_u
ON products_u
AFTER UPDATE
AS
BEGIN
    SET NOCOUNT ON;

    INSERT INTO products_log_u (product_id, pro_quantity, date, action)
    SELECT 
        d.product_id,
        d.pro_quantity,
        GETDATE(),
        'UPDATE'
    FROM inserted i
    INNER JOIN deleted d ON i.product_id = d.product_id
    WHERE 
        ISNULL(i.product_name, '') <> ISNULL(d.product_name, '')
        OR ISNULL(i.pro_quantity, -1) <> ISNULL(d.pro_quantity, -1)
        OR ISNULL(i.unit_price, -1) <> ISNULL(d.unit_price, -1);
END;
GO
-- Insert sample data
INSERT INTO products_u (product_id, product_name, pro_quantity, unit_price)
VALUES (1, 'Product X', 100, 20.00);
GO

-- Update product to trigger logging
UPDATE products_u
SET product_name = 'Product X Updated', pro_quantity = 120
WHERE product_id = 1;
GO

-- View the log
SELECT * FROM products_log_u;

-------------------------------------------------------------------------Task 3------------------------------------------------------------
CREATE TABLE products_13(
    product_id INT PRIMARY KEY,
    product_name VARCHAR(100),
    quantity INT,
    unit_price DECIMAL(10, 2)
);

INSERT INTO products_13 (product_id, product_name, quantity, unit_price)
VALUES 
(1, 'Product A', 100, 10.50),
(2, 'Product B', 200, 15.75),
(3, 'Product C', 150, 20.00),
(5, 'Product D', 120, 25.00);

GO  -- End the current batch here

CREATE TRIGGER trg_InsteadOfDelete_Products_13
ON products_13
INSTEAD OF DELETE
AS
BEGIN
    IF EXISTS (SELECT 1 FROM deleted WHERE product_id = 5)
    BEGIN
        SELECT 'Product with product_id = 5 cannot be deleted.' AS Message;
    END
    ELSE
    BEGIN
        DELETE FROM products_13 WHERE product_id IN (SELECT product_id FROM deleted);
    END
END;
GO

DELETE FROM products_13 WHERE product_id = 5;
DELETE FROM products_13 WHERE product_id = 1;

-------------------------------------------------------------------------Task 2------------------------------------------------------------
CREATE TABLE products_7 (
    product_id INT PRIMARY KEY,
    product_name VARCHAR(100),
    quantity INT,
    unit_price DECIMAL(10, 2)
);
GO

INSERT INTO products_7 (product_id, product_name, quantity, unit_price)
VALUES 
(1, 'Product A', 50, 12.50),
(2, 'Product B', 100, 20.00),
(3, 'Product C', 75, 15.75);
GO

CREATE TABLE deleted_products_log_7 (
    product_id INT,
    product_name VARCHAR(100),
    quantity INT,
    unit_price DECIMAL(10, 2),
    deleted_at DATETIME
);
GO

CREATE TRIGGER trg_AfterDelete_Products_7
ON products_7
AFTER DELETE
AS
BEGIN
    SET NOCOUNT ON;

    INSERT INTO deleted_products_log_7 (product_id, product_name, quantity, unit_price, deleted_at)
    SELECT 
        product_id,
        product_name,
        quantity,
        unit_price,
        GETDATE()
    FROM deleted;
END;
GO

DELETE FROM products_7 WHERE product_id = 2;

SELECT * FROM deleted_products_log_7;


-------------------------------------------------------------------------Task 1------------------------------------------------------------

-- Create the products table
CREATE TABLE productss (
    product_id INT PRIMARY KEY,
    product_name VARCHAR(100),
    pro_quantity INT,
    unit_price DECIMAL(10, 2)
);
GO

CREATE TABLE products_logs (
    product_id INT,
    pro_quantity INT,
    date DATETIME,
    action VARCHAR(20)
);
GO

CREATE TRIGGER trg_InsertProductLogs
ON productss
AFTER INSERT
AS
BEGIN
    SET NOCOUNT ON;

    INSERT INTO products_logs (product_id, pro_quantity, date, action)
    SELECT 
        product_id,
        pro_quantity,
        GETDATE(),
        'INSERT'
    FROM inserted;
END;
GO

INSERT INTO productss (product_id, product_name, pro_quantity, unit_price)
VALUES (1, 'Product A', 100, 12.50);

SELECT * FROM products_logs;
