DROP DATABASE IF EXISTS TROPICSIP;
CREATE DATABASE TROPICSIP;

USE TROPICSIP;

-- 1. Create Location Tables (No Foreign Keys)
CREATE TABLE ZipCode_Location (
    ZipCode VARCHAR(10) PRIMARY KEY,
    State VARCHAR(50) NOT NULL,
    Country VARCHAR(50) NOT NULL
);

-- 2. Create Address Table (Depends on ZipCode_Location)
CREATE TABLE Address (
    AddressID INT PRIMARY KEY AUTO_INCREMENT,
    StreetName VARCHAR(255) NOT NULL,
    ZipCode VARCHAR(10),
    FOREIGN KEY (ZipCode) REFERENCES ZipCode_Location(ZipCode)
);

-- 3. Create Category Table (No Foreign Keys)
CREATE TABLE Category (
    CategoryID INT PRIMARY KEY AUTO_INCREMENT,
    CategoryName VARCHAR(50) UNIQUE NOT NULL
);

-- 4. Create Main User Tables (Depends on Address)
CREATE TABLE Customer (
    CustomerID INT PRIMARY KEY AUTO_INCREMENT,
    C_FirstName VARCHAR(50) NOT NULL,
    C_LastName VARCHAR(50) NOT NULL,
    C_DOB DATE NOT NULL,
    C_Email VARCHAR(100) UNIQUE NOT NULL,
    AddressID INT NOT NULL,
    FOREIGN KEY (AddressID) REFERENCES Address(AddressID)
);

CREATE TABLE Farmer (
    FarmerID INT PRIMARY KEY AUTO_INCREMENT,
    F_FirstName VARCHAR(50) NOT NULL,
    F_LastName VARCHAR(50) NOT NULL,
    F_DOB DATE NOT NULL,
    F_Email VARCHAR(100) UNIQUE NOT NULL,
    AddressID INT NOT NULL,
    FOREIGN KEY (AddressID) REFERENCES Address(AddressID)
);

-- 5. Create Phone Tables (Depends on Customer and Farmer)
CREATE TABLE Customer_Phone (
    PhoneID INT PRIMARY KEY AUTO_INCREMENT,
    CustomerID INT NOT NULL,
    PhoneNumber VARCHAR(15) NOT NULL,
    FOREIGN KEY (CustomerID) REFERENCES Customer(CustomerID) ON DELETE CASCADE
);

CREATE TABLE Farmer_Phone (
    PhoneID INT PRIMARY KEY AUTO_INCREMENT,
    FarmerID INT NOT NULL,
    PhoneNumber VARCHAR(15) NOT NULL,
    FOREIGN KEY (FarmerID) REFERENCES Farmer(FarmerID) ON DELETE CASCADE
);

-- 6. Create Raw Material Tables (Fruit has no FKs, Supply depends on Farmer/Fruit)
CREATE TABLE Fruit (
    FruitID INT PRIMARY KEY AUTO_INCREMENT,
    FruitName VARCHAR(50) UNIQUE NOT NULL,
    Total_Stock DECIMAL(10,2) CHECK (Total_Stock >= 0)
);

CREATE TABLE Supply_Log (
    FarmerID INT,
    FruitID INT,
    SupplyDate DATE NOT NULL,
    Supplied_Qty DECIMAL(10,2) CHECK (Supplied_Qty > 0),
    PRIMARY KEY (FarmerID, FruitID, SupplyDate),
    FOREIGN KEY (FarmerID) REFERENCES Farmer(FarmerID),
    FOREIGN KEY (FruitID) REFERENCES Fruit(FruitID)
);

-- 7. Create Product Catalog (Depends on Category)
CREATE TABLE Product (
    ProductID INT PRIMARY KEY AUTO_INCREMENT,
    ProductName VARCHAR(100) UNIQUE NOT NULL,
    Volume_ml INT NOT NULL,
    UnitPrice DECIMAL(8,2) CHECK (UnitPrice > 0),
    MfgDate DATE NOT NULL,
    ExpiryDate DATE NOT NULL,
    CategoryID INT NOT NULL,
    FOREIGN KEY (CategoryID) REFERENCES Category(CategoryID)
);

-- 8. Create Transaction Tables (Depends on Customer and Product)
-- Note: We use backticks around `Order` because it is a reserved word in SQL.
CREATE TABLE `Order` (
    OrderID INT PRIMARY KEY AUTO_INCREMENT,
    OrderDate DATETIME DEFAULT CURRENT_TIMESTAMP,
    OrderStatus ENUM('Processing', 'Shipped', 'Delivered', 'Cancelled') NOT NULL,
    CustomerID INT NOT NULL,
    FOREIGN KEY (CustomerID) REFERENCES Customer(CustomerID)
);

CREATE TABLE Payment (
    TransactionID INT PRIMARY KEY AUTO_INCREMENT,
    OrderID INT UNIQUE NOT NULL,
    PaymentMethod VARCHAR(50) NOT NULL,
    TransDate DATETIME DEFAULT CURRENT_TIMESTAMP,
    PaymentStatus ENUM('Success', 'Failed', 'Pending') NOT NULL,
    FOREIGN KEY (OrderID) REFERENCES `Order`(OrderID)
);

-- 9. Create M:N Bridge for Orders (Depends on Order and Product)
CREATE TABLE Order_Item (
    OrderID INT,
    ProductID INT,
    QuantityBought INT CHECK (QuantityBought > 0),
    PriceAtPurchase DECIMAL(8,2) NOT NULL,
    PRIMARY KEY (OrderID, ProductID),
    FOREIGN KEY (OrderID) REFERENCES `Order`(OrderID),
    FOREIGN KEY (ProductID) REFERENCES Product(ProductID)
);

-- DATA INSERTION
-- 1. Insert Locations first
INSERT INTO ZipCode_Location (ZipCode, State, Country) VALUES 
('140401', 'Punjab', 'India'),
('110001', 'Delhi', 'India');

-- 2. Insert Addresses
INSERT INTO Address (StreetName, ZipCode) VALUES 
('Chitkara University Campus', '140401'),
('123 Farmer Market Road', '140401'),
('45 Connaught Place', '110001');

-- 3. Insert Categories
INSERT INTO Category (CategoryName) VALUES 
('Tropical Juices'),
('Citrus Juices');

-- 4. Insert Users (Customers and Farmers)
INSERT INTO Customer (C_FirstName, C_LastName, C_DOB, C_Email, AddressID) VALUES 
('Suman', 'Jyotishi', '2005-08-15', 'jyotishisuman06@gmail.com', 1),
('Aarav', 'Sharma', '2001-04-12', 'aarav.s@example.com', 3);

INSERT INTO Farmer (F_FirstName, F_LastName, F_DOB, F_Email, AddressID) VALUES 
('Raj', 'Singh', '1985-02-20', 'raj.farms@example.com', 2),
('Vikram', 'Das', '1978-11-05', 'vikram.das@example.com', 1);

-- 5. Insert Phones
INSERT INTO Customer_Phone (CustomerID, PhoneNumber) VALUES 
(1, '9204869140'),
(2, '9876543210');

INSERT INTO Farmer_Phone (FarmerID, PhoneNumber) VALUES 
(1, '9988776655'),
(2, '9123456780');

-- 6. Insert Raw Materials & Supply Logs
INSERT INTO Fruit (FruitName, Total_Stock) VALUES 
('Raw Mango', 500.00),
('Raw Orange', 300.00);

INSERT INTO Supply_Log (FarmerID, FruitID, SupplyDate, Supplied_Qty) VALUES 
(1, 1, '2026-10-01', 200.00),
(2, 2, '2026-10-05', 150.00);

-- 7. Insert Product Catalog
INSERT INTO Product (ProductName, Volume_ml, UnitPrice, MfgDate, ExpiryDate, CategoryID) VALUES 
('Mango Splash', 500, 60.00, '2026-10-10', '2027-01-10', 1),
('Orange Tang', 1000, 120.00, '2026-10-12', '2027-01-12', 2);

-- 8. Insert Transactions (Orders and Payments)
INSERT INTO `Order` (OrderDate, OrderStatus, CustomerID) VALUES 
('2026-11-01 10:30:00', 'Delivered', 1),
('2026-11-10 14:15:00', 'Processing', 2);

INSERT INTO Payment (OrderID, PaymentMethod, TransDate, PaymentStatus) VALUES 
(1, 'UPI', '2026-11-01 10:35:00', 'Success'),
(2, 'Credit Card', '2026-11-10 14:16:00', 'Pending');

-- 9. Insert Order Items (Bridge Table)
INSERT INTO Order_Item (OrderID, ProductID, QuantityBought, PriceAtPurchase) VALUES 
(1, 1, 2, 60.00),
(1, 2, 1, 120.00),
(2, 1, 5, 60.00);