create database Agrimarket_db;
use Agrimarket_db;
CREATE TABLE Farmers (
    Farmer_ID INT PRIMARY KEY,
    Farmer_Name VARCHAR(100),
    District VARCHAR(100),
    State VARCHAR(100),
    Total_Land_Acres DECIMAL(10,2),
    Farmer_Category VARCHAR(50)
);
CREATE TABLE Crops (
    Crop_ID INT PRIMARY KEY,
    Crop_Name VARCHAR(100),
    Crop_Category VARCHAR(100),
    Unit VARCHAR(30),
    Indicative_Price_Per_Kg DECIMAL(10,2),
    Indicative_High_Price_Per_Kg DECIMAL(10,2)
);
CREATE TABLE Markets (
    Market_ID INT PRIMARY KEY,
    Market_Name VARCHAR(150),
    District VARCHAR(100),
    State VARCHAR(100)
);
CREATE TABLE Cultivation (
    Cultivation_ID INT PRIMARY KEY,
    Farmer_ID INT,
    Crop_ID INT,
    Land_Area_Acres DECIMAL(10,2),
    Season VARCHAR(50),
    Sowing_Date DATE,
    Production_Kg DECIMAL(12,2),

    FOREIGN KEY (Farmer_ID) REFERENCES Farmers(Farmer_ID),
    FOREIGN KEY (Crop_ID) REFERENCES Crops(Crop_ID)
);
CREATE TABLE Expenses (
    Expense_ID INT PRIMARY KEY,
    Cultivation_ID INT,
    Expense_Type VARCHAR(100),
    Amount DECIMAL(12,2),
    Expense_Date DATE,

    FOREIGN KEY (Cultivation_ID)
    REFERENCES Cultivation(Cultivation_ID)
);
CREATE TABLE Sales (
    Sales_ID INT PRIMARY KEY,
    Cultivation_ID INT,
    Market_ID INT,
    Sale_Date DATE,
    Quantity_Sold_Kg DECIMAL(12,2),
    Selling_Price_Per_Kg DECIMAL(10,2),
    Gross_Revenue_Rs DECIMAL(14,2),

    FOREIGN KEY (Cultivation_ID)
    REFERENCES Cultivation(Cultivation_ID),

    FOREIGN KEY (Market_ID)
    REFERENCES Markets(Market_ID)
);
CREATE TABLE Market_Prices (
    Price_ID INT PRIMARY KEY,
    Market_ID INT,
    Crop_ID INT,
    Price_Date DATE,
    Min_Price DECIMAL(10,2),
    Max_Price DECIMAL(10,2),
    Modal_Price DECIMAL(10,2),
    Data_Type VARCHAR(50),

    FOREIGN KEY (Market_ID) REFERENCES Markets(Market_ID),
    FOREIGN KEY (Crop_ID) REFERENCES Crops(Crop_ID)
);
SHOW TABLES;



SHOW CREATE TABLE Farmers;
SHOW CREATE TABLE Cultivation;

USE Agrimarket_db;

ALTER TABLE Cultivation
DROP FOREIGN KEY cultivation_ibfk_1;

ALTER TABLE Expenses
DROP FOREIGN KEY expenses_ibfk_1;

ALTER TABLE Sales
DROP FOREIGN KEY sales_ibfk_1;

SHOW CREATE TABLE Cultivation;
SHOW CREATE TABLE Expenses;
SHOW CREATE TABLE Sales;
SHOW CREATE TABLE market_prices;
SHOW CREATE TABLE markets;
SHOW CREATE TABLE crops;

ALTER TABLE Farmers
MODIFY Farmer_ID VARCHAR(10) NOT NULL;

ALTER TABLE Cultivation
MODIFY Farmer_ID VARCHAR(10) DEFAULT NULL;

ALTER TABLE Cultivation
MODIFY Cultivation_ID VARCHAR(10) NOT NULL;

ALTER TABLE Expenses
MODIFY Cultivation_ID VARCHAR(10) DEFAULT NULL;

ALTER TABLE Sales
MODIFY Cultivation_ID VARCHAR(10) DEFAULT NULL;


