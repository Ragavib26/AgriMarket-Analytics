

USE Agrimarket_db;
DESCRIBE Expenses;
DESCRIBE Sales;

select * from Farmers;
select * from Crops;
select * from Cultivation;
select count(*) from Cultivation;
ALTER TABLE Expenses
MODIFY Expense_ID VARCHAR(10) NOT NULL;
select * from Expenses;
ALTER TABLE Sales
MODIFY Sales_ID VARCHAR(10) NOT NULL;
SELECT COUNT(*) FROM Sales;
SELECT Sales_ID FROM Sales LIMIT 10;
select * from Sales;
ALTER TABLE Market_Prices
MODIFY Price_ID VARCHAR(10) NOT NULL;
DESCRIBE Market_Prices;

SELECT 'Farmers' AS Table_Name, COUNT(*) AS Total_Records FROM Farmers
UNION ALL
SELECT 'Crops', COUNT(*) FROM Crops
UNION ALL
SELECT 'Markets', COUNT(*) FROM Markets
UNION ALL
SELECT 'Cultivation', COUNT(*) FROM Cultivation
UNION ALL
SELECT 'Expenses', COUNT(*) FROM Expenses
UNION ALL
SELECT 'Sales', COUNT(*) FROM Sales
UNION ALL
SELECT 'Market_Prices', COUNT(*) FROM Market_Prices;

SELECT c.Cultivation_ID, c.Crop_ID
FROM Cultivation c
LEFT JOIN Crops cr ON c.Crop_ID = cr.Crop_ID
WHERE cr.Crop_ID IS NULL;

SELECT e.Expense_ID, e.Cultivation_ID
FROM Expenses e
LEFT JOIN Cultivation c
ON e.Cultivation_ID = c.Cultivation_ID
WHERE c.Cultivation_ID IS NULL;

SELECT s.Sales_ID, s.Cultivation_ID
FROM Sales s
LEFT JOIN Cultivation c
ON s.Cultivation_ID = c.Cultivation_ID
WHERE c.Cultivation_ID IS NULL;

SELECT s.Sales_ID, s.Market_ID
FROM Sales s
LEFT JOIN Markets m
ON s.Market_ID = m.Market_ID
WHERE m.Market_ID IS NULL;

SELECT mp.Price_ID, mp.Market_ID
FROM Market_Prices mp
LEFT JOIN Markets m
ON mp.Market_ID = m.Market_ID
WHERE m.Market_ID IS NULL;

SELECT mp.Price_ID, mp.Crop_ID
FROM Market_Prices mp
LEFT JOIN Crops cr
ON mp.Crop_ID = cr.Crop_ID
WHERE cr.Crop_ID IS NULL;

SELECT
    f.Farmer_ID,
    f.Farmer_Name,
    f.District,
    COUNT(c.Cultivation_ID) AS Total_Cultivations,
    SUM(c.Land_Area_Acres) AS Total_Land_Cultivated,
    SUM(c.Production_Kg) AS Total_Production_Kg
FROM Farmers f
LEFT JOIN Cultivation c
    ON f.Farmer_ID = c.Farmer_ID
GROUP BY
    f.Farmer_ID,
    f.Farmer_Name,
    f.District
ORDER BY Total_Production_Kg DESC;


SELECT
    cr.Crop_ID,
    cr.Crop_Name,
    cr.Crop_Category,
    COUNT(c.Cultivation_ID) AS Total_Cultivations,
    SUM(c.Land_Area_Acres) AS Total_Land_Acres,
    SUM(c.Production_Kg) AS Total_Production_Kg,
    ROUND(
        SUM(c.Production_Kg) / NULLIF(SUM(c.Land_Area_Acres), 0),
        2
    ) AS Production_Per_Acre
FROM Crops cr
LEFT JOIN Cultivation c
    ON cr.Crop_ID = c.Crop_ID
GROUP BY
    cr.Crop_ID,
    cr.Crop_Name,
    cr.Crop_Category
ORDER BY Total_Production_Kg DESC;


SELECT
    c.Cultivation_ID,
    c.Farmer_ID,
    cr.Crop_Name,
    c.Land_Area_Acres,
    COALESCE(SUM(e.Amount), 0) AS Total_Expenses_Rs
FROM Cultivation c
JOIN Crops cr
    ON c.Crop_ID = cr.Crop_ID
LEFT JOIN Expenses e
    ON c.Cultivation_ID = e.Cultivation_ID
GROUP BY
    c.Cultivation_ID,
    c.Farmer_ID,
    cr.Crop_Name,
    c.Land_Area_Acres
ORDER BY Total_Expenses_Rs DESC;


WITH Expense_Summary AS (
    SELECT
        Cultivation_ID,
        SUM(Amount) AS Total_Expenses
    FROM Expenses
    GROUP BY Cultivation_ID
),
Sales_Summary AS (
    SELECT
        Cultivation_ID,
        SUM(Gross_Revenue_Rs) AS Total_Revenue
    FROM Sales
    GROUP BY Cultivation_ID
)
SELECT
    f.Farmer_ID,
    f.Farmer_Name,
    SUM(COALESCE(ss.Total_Revenue, 0)) AS Total_Revenue_Rs,
    SUM(COALESCE(es.Total_Expenses, 0)) AS Total_Expenses_Rs,
    SUM(COALESCE(ss.Total_Revenue, 0))
      - SUM(COALESCE(es.Total_Expenses, 0)) AS Recorded_Profit_Rs
FROM Farmers f
JOIN Cultivation c
    ON f.Farmer_ID = c.Farmer_ID
LEFT JOIN Sales_Summary ss
    ON c.Cultivation_ID = ss.Cultivation_ID
LEFT JOIN Expense_Summary es
    ON c.Cultivation_ID = es.Cultivation_ID
GROUP BY
    f.Farmer_ID,
    f.Farmer_Name
ORDER BY Recorded_Profit_Rs DESC;


SELECT
    m.Market_Name,
    cr.Crop_Name,
    ROUND(AVG(mp.Min_Price), 2) AS Average_Min_Price,
    ROUND(AVG(mp.Max_Price), 2) AS Average_Max_Price,
    ROUND(AVG(mp.Modal_Price), 2) AS Average_Modal_Price
FROM Market_Prices mp
JOIN Markets m
    ON mp.Market_ID = m.Market_ID
JOIN Crops cr
    ON mp.Crop_ID = cr.Crop_ID
GROUP BY
    m.Market_ID,
    m.Market_Name,
    cr.Crop_ID,
    cr.Crop_Name
ORDER BY cr.Crop_Name, Average_Modal_Price DESC;


SELECT
    DATE_FORMAT(Price_Date, '%Y-%m') AS Month,
    cr.Crop_Name,
    ROUND(AVG(mp.Modal_Price), 2) AS Average_Modal_Price,
    ROUND(MIN(mp.Modal_Price), 2) AS Lowest_Modal_Price,
    ROUND(MAX(mp.Modal_Price), 2) AS Highest_Modal_Price
FROM Market_Prices mp
JOIN Crops cr
    ON mp.Crop_ID = cr.Crop_ID
GROUP BY
    DATE_FORMAT(Price_Date, '%Y-%m'),
    cr.Crop_ID,
    cr.Crop_Name
ORDER BY Month, cr.Crop_Name;


WITH Expense_Summary AS (
    SELECT
        Cultivation_ID,
        SUM(Amount) AS Total_Expenses
    FROM Expenses
    GROUP BY Cultivation_ID
),
Sales_Summary AS (
    SELECT
        Cultivation_ID,
        SUM(Gross_Revenue_Rs) AS Total_Revenue
    FROM Sales
    GROUP BY Cultivation_ID
)
SELECT
    cr.Crop_Name,
    COUNT(c.Cultivation_ID) AS Total_Cultivations,
    SUM(COALESCE(ss.Total_Revenue, 0)) AS Total_Revenue_Rs,
    SUM(COALESCE(es.Total_Expenses, 0)) AS Total_Expenses_Rs,
    SUM(COALESCE(ss.Total_Revenue, 0))
      - SUM(COALESCE(es.Total_Expenses, 0)) AS Recorded_Profit_Rs
FROM Cultivation c
JOIN Crops cr
    ON c.Crop_ID = cr.Crop_ID
LEFT JOIN Sales_Summary ss
    ON c.Cultivation_ID = ss.Cultivation_ID
LEFT JOIN Expense_Summary es
    ON c.Cultivation_ID = es.Cultivation_ID
GROUP BY cr.Crop_ID, cr.Crop_Name
ORDER BY Recorded_Profit_Rs DESC;


WITH Expense_Summary AS (
    SELECT
        Cultivation_ID,
        SUM(Amount) AS Total_Expenses
    FROM Expenses
    GROUP BY Cultivation_ID
),
Sales_Summary AS (
    SELECT
        Cultivation_ID,
        SUM(Gross_Revenue_Rs) AS Total_Revenue
    FROM Sales
    GROUP BY Cultivation_ID
)
SELECT
    f.Farmer_ID,
    f.Farmer_Name,
    ROUND(SUM(COALESCE(ss.Total_Revenue, 0)), 2) AS Total_Revenue_Rs,
    ROUND(SUM(COALESCE(es.Total_Expenses, 0)), 2) AS Total_Expenses_Rs,
    ROUND(
        SUM(COALESCE(ss.Total_Revenue, 0))
        - SUM(COALESCE(es.Total_Expenses, 0)), 2
    ) AS Recorded_Profit_Rs,
    ROUND(
        (
            SUM(COALESCE(ss.Total_Revenue, 0))
            - SUM(COALESCE(es.Total_Expenses, 0))
        ) / NULLIF(SUM(c.Land_Area_Acres), 0), 2
    ) AS Profit_Per_Acre_Rs
FROM Farmers f
JOIN Cultivation c
    ON f.Farmer_ID = c.Farmer_ID
LEFT JOIN Sales_Summary ss
    ON c.Cultivation_ID = ss.Cultivation_ID
LEFT JOIN Expense_Summary es
    ON c.Cultivation_ID = es.Cultivation_ID
GROUP BY f.Farmer_ID, f.Farmer_Name
ORDER BY Profit_Per_Acre_Rs DESC;


WITH Expense_Summary AS (
    SELECT
        Cultivation_ID,
        SUM(Amount) AS Total_Expenses
    FROM Expenses
    GROUP BY Cultivation_ID
),
Sales_Summary AS (
    SELECT
        Cultivation_ID,
        SUM(Gross_Revenue_Rs) AS Total_Revenue
    FROM Sales
    GROUP BY Cultivation_ID
)
SELECT
    cr.Crop_Name,
    SUM(c.Land_Area_Acres) AS Total_Land_Acres,
    SUM(COALESCE(ss.Total_Revenue, 0)) AS Total_Revenue_Rs,
    SUM(COALESCE(es.Total_Expenses, 0)) AS Total_Expenses_Rs,
    SUM(COALESCE(ss.Total_Revenue, 0))
      - SUM(COALESCE(es.Total_Expenses, 0)) AS Recorded_Profit_Rs,
    ROUND(
        (
            SUM(COALESCE(ss.Total_Revenue, 0))
            - SUM(COALESCE(es.Total_Expenses, 0))
        ) / NULLIF(SUM(c.Land_Area_Acres), 0),
        2
    ) AS Profit_Per_Acre_Rs
FROM Cultivation c
JOIN Crops cr
    ON c.Crop_ID = cr.Crop_ID
LEFT JOIN Sales_Summary ss
    ON c.Cultivation_ID = ss.Cultivation_ID
LEFT JOIN Expense_Summary es
    ON c.Cultivation_ID = es.Cultivation_ID
GROUP BY cr.Crop_ID, cr.Crop_Name
ORDER BY Profit_Per_Acre_Rs DESC;

DESCRIBE Sales;


SELECT
    Sales_ID,
    Quantity_Sold_Kg,
    Selling_Price_Per_Kg,
    Gross_Revenue_Rs,
    ROUND(
        Quantity_Sold_Kg * Selling_Price_Per_Kg,
        2
    ) AS Calculated_Revenue,
    ROUND(
        Gross_Revenue_Rs -
        (Quantity_Sold_Kg * Selling_Price_Per_Kg),
        2
    ) AS Revenue_Difference
FROM Sales
WHERE ABS(
    Gross_Revenue_Rs -
    (Quantity_Sold_Kg * Selling_Price_Per_Kg)
) > 0.01;


WITH Expense_Summary AS (
    SELECT
        Cultivation_ID,
        SUM(Amount) AS Total_Expenses
    FROM Expenses
    GROUP BY Cultivation_ID
),
Sales_Summary AS (
    SELECT
        Cultivation_ID,
        SUM(Gross_Revenue_Rs) AS Total_Revenue
    FROM Sales
    GROUP BY Cultivation_ID
)
SELECT
    f.District,
    COUNT(DISTINCT f.Farmer_ID) AS Total_Farmers,
    ROUND(SUM(c.Land_Area_Acres), 2) AS Total_Land_Acres,
    ROUND(SUM(c.Production_Kg), 2) AS Total_Production_Kg,
    ROUND(SUM(COALESCE(ss.Total_Revenue, 0)), 2) AS Total_Revenue_Rs,
    ROUND(SUM(COALESCE(es.Total_Expenses, 0)), 2) AS Total_Expenses_Rs,
    ROUND(
        SUM(COALESCE(ss.Total_Revenue, 0)) -
        SUM(COALESCE(es.Total_Expenses, 0)),
        2
    ) AS Recorded_Profit_Rs
FROM Farmers f
JOIN Cultivation c
    ON f.Farmer_ID = c.Farmer_ID
LEFT JOIN Sales_Summary ss
    ON c.Cultivation_ID = ss.Cultivation_ID
LEFT JOIN Expense_Summary es
    ON c.Cultivation_ID = es.Cultivation_ID
GROUP BY f.District
ORDER BY Recorded_Profit_Rs DESC;


WITH Expense_Summary AS (
    SELECT
        Cultivation_ID,
        SUM(Amount) AS Total_Expenses
    FROM Expenses
    GROUP BY Cultivation_ID
),
Sales_Summary AS (
    SELECT
        Cultivation_ID,
        SUM(Gross_Revenue_Rs) AS Total_Revenue
    FROM Sales
    GROUP BY Cultivation_ID
)
SELECT
    f.District,
    ROUND(SUM(c.Land_Area_Acres), 2) AS Total_Land_Acres,
    ROUND(
        SUM(COALESCE(ss.Total_Revenue, 0)) -
        SUM(COALESCE(es.Total_Expenses, 0)),
        2
    ) AS Recorded_Profit_Rs,
    ROUND(
        (
            SUM(COALESCE(ss.Total_Revenue, 0)) -
            SUM(COALESCE(es.Total_Expenses, 0))
        ) / NULLIF(SUM(c.Land_Area_Acres), 0),
        2
    ) AS Profit_Per_Acre_Rs
FROM Farmers f
JOIN Cultivation c
    ON f.Farmer_ID = c.Farmer_ID
LEFT JOIN Sales_Summary ss
    ON c.Cultivation_ID = ss.Cultivation_ID
LEFT JOIN Expense_Summary es
    ON c.Cultivation_ID = es.Cultivation_ID
GROUP BY f.District
ORDER BY Profit_Per_Acre_Rs DESC;


SELECT
    cr.Crop_Name,
    COUNT(DISTINCT c.Cultivation_ID) AS Total_Cultivations,
    ROUND(SUM(s.Quantity_Sold_Kg), 2) AS Total_Quantity_Sold_Kg,
    ROUND(SUM(s.Gross_Revenue_Rs), 2) AS Total_Revenue_Rs,
    ROUND(AVG(s.Selling_Price_Per_Kg), 2) AS Average_Selling_Price_Rs
FROM Sales s
JOIN Cultivation c
    ON s.Cultivation_ID = c.Cultivation_ID
JOIN Crops cr
    ON c.Crop_ID = cr.Crop_ID
GROUP BY cr.Crop_ID, cr.Crop_Name
ORDER BY Total_Quantity_Sold_Kg DESC;


SELECT
    m.Market_Name,
    COUNT(s.Sales_ID) AS Total_Sales,
    ROUND(SUM(s.Quantity_Sold_Kg), 2) AS Total_Quantity_Sold_Kg,
    ROUND(SUM(s.Gross_Revenue_Rs), 2) AS Total_Revenue_Rs,
    ROUND(AVG(s.Selling_Price_Per_Kg), 2) AS Average_Selling_Price_Rs
FROM Sales s
JOIN Markets m
    ON s.Market_ID = m.Market_ID
GROUP BY m.Market_ID, m.Market_Name
ORDER BY Total_Revenue_Rs DESC;


DESCRIBE Market_Prices;


SELECT
    cr.Crop_Name,
    ROUND(AVG(mp.Modal_Price), 2) AS Average_Modal_Price,
    ROUND(MIN(mp.Modal_Price), 2) AS Lowest_Modal_Price,
    ROUND(MAX(mp.Modal_Price), 2) AS Highest_Modal_Price,
    ROUND(
        MAX(mp.Modal_Price) - MIN(mp.Modal_Price),
        2
    ) AS Price_Variation
FROM Market_Prices mp
JOIN Crops cr
    ON mp.Crop_ID = cr.Crop_ID
GROUP BY cr.Crop_ID, cr.Crop_Name
ORDER BY Price_Variation DESC;


SELECT
    cr.Crop_Name,
    m.Market_Name,
    ROUND(AVG(mp.Modal_Price), 2) AS Average_Modal_Price,
    ROUND(MIN(mp.Modal_Price), 2) AS Lowest_Price,
    ROUND(MAX(mp.Modal_Price), 2) AS Highest_Price
FROM Market_Prices mp
JOIN Crops cr
    ON mp.Crop_ID = cr.Crop_ID
JOIN Markets m
    ON mp.Market_ID = m.Market_ID
GROUP BY
    cr.Crop_ID,
    cr.Crop_Name,
    m.Market_ID,
    m.Market_Name
ORDER BY
    cr.Crop_Name,
    Average_Modal_Price DESC;


SELECT
    cr.Crop_Name,
    MONTH(mp.Price_Date) AS Month_Number,
    MONTHNAME(mp.Price_Date) AS Month_Name,
    ROUND(AVG(mp.Modal_Price), 2) AS Average_Modal_Price
FROM Market_Prices mp
JOIN Crops cr
    ON mp.Crop_ID = cr.Crop_ID
GROUP BY
    cr.Crop_ID,
    cr.Crop_Name,
    YEAR(mp.Price_Date),
    MONTH(mp.Price_Date),
    MONTHNAME(mp.Price_Date)
ORDER BY
    cr.Crop_Name,
    YEAR(mp.Price_Date),
    MONTH(mp.Price_Date);


SELECT
    f.Farmer_ID,
    f.Farmer_Name,
    f.District,
    ROUND(SUM(c.Land_Area_Acres), 2) AS Total_Land_Acres,
    ROUND(SUM(c.Production_Kg), 2) AS Total_Production_Kg,
    ROUND(
        SUM(c.Production_Kg) /
        NULLIF(SUM(c.Land_Area_Acres), 0),
        2
    ) AS Production_Per_Acre_Kg
FROM Farmers f
JOIN Cultivation c
    ON f.Farmer_ID = c.Farmer_ID
GROUP BY
    f.Farmer_ID,
    f.Farmer_Name,
    f.District
ORDER BY Production_Per_Acre_Kg DESC;


SELECT
    cr.Crop_Name,
    COUNT(c.Cultivation_ID) AS Total_Cultivations,
    ROUND(SUM(c.Land_Area_Acres), 2) AS Total_Land_Acres,
    ROUND(SUM(c.Production_Kg), 2) AS Total_Production_Kg,
    ROUND(
        SUM(c.Production_Kg) /
        NULLIF(SUM(c.Land_Area_Acres), 0),
        2
    ) AS Production_Per_Acre_Kg
FROM Cultivation c
JOIN Crops cr
    ON c.Crop_ID = cr.Crop_ID
GROUP BY cr.Crop_ID, cr.Crop_Name
ORDER BY Production_Per_Acre_Kg DESC;


SELECT
    COUNT(*) AS Total_Cultivation_Records,
    SUM(CASE WHEN Production_Kg IS NULL THEN 1 ELSE 0 END)
        AS Missing_Production_Records,
    SUM(CASE WHEN Land_Area_Acres IS NULL THEN 1 ELSE 0 END)
        AS Missing_Land_Records,
    SUM(CASE WHEN Production_Kg <= 0 THEN 1 ELSE 0 END)
        AS Non_Positive_Production_Records,
    SUM(CASE WHEN Land_Area_Acres <= 0 THEN 1 ELSE 0 END)
        AS Non_Positive_Land_Records
FROM Cultivation;


SELECT
    Cultivation_ID,
    Farmer_ID,
    Crop_ID,
    Land_Area_Acres,
    Season,
    Sowing_Date,
    Production_Kg
FROM Cultivation
WHERE Production_Kg IS NULL;


SELECT
    'Farmers' AS Table_Name,
    COUNT(*) AS Total_Records,
    SUM(CASE WHEN District IS NULL OR TRIM(District) = '' THEN 1 ELSE 0 END) AS Missing_Values
FROM Farmers

UNION ALL

SELECT
    'Cultivation',
    COUNT(*),
    SUM(CASE WHEN Production_Kg IS NULL THEN 1 ELSE 0 END)
FROM Cultivation

UNION ALL

SELECT
    'Sales',
    COUNT(*),
    SUM(CASE WHEN Gross_Revenue_Rs IS NULL THEN 1 ELSE 0 END)
FROM Sales

UNION ALL

SELECT
    'Expenses',
    COUNT(*),
    SUM(CASE WHEN Amount IS NULL THEN 1 ELSE 0 END)
FROM Expenses

UNION ALL

SELECT
    'Market_Prices',
    COUNT(*),
    SUM(CASE WHEN Modal_Price IS NULL THEN 1 ELSE 0 END)
FROM Market_Prices;


SELECT *
FROM Expenses
WHERE Amount IS NULL;


SELECT *
FROM Market_Prices
WHERE Modal_Price IS NULL;


SELECT *
FROM Farmers
WHERE District IS NULL
   OR TRIM(District) = '';


SELECT
    c.Cultivation_ID,
    c.Production_Kg,
    SUM(s.Quantity_Sold_Kg) AS Total_Quantity_Sold
FROM Cultivation c
JOIN Sales s
    ON c.Cultivation_ID = s.Cultivation_ID
WHERE c.Production_Kg IS NOT NULL
GROUP BY
    c.Cultivation_ID,
    c.Production_Kg
HAVING SUM(s.Quantity_Sold_Kg) > c.Production_Kg;


SELECT
    Sales_ID,
    COUNT(*) AS Duplicate_Count
FROM Sales
GROUP BY Sales_ID
HAVING COUNT(*) > 1;


SELECT
    Cultivation_ID,
    COUNT(*) AS Duplicate_Count
FROM Cultivation
GROUP BY Cultivation_ID
HAVING COUNT(*) > 1;


SELECT
    Expense_ID,
    COUNT(*) AS Duplicate_Count
FROM Expenses
GROUP BY Expense_ID
HAVING COUNT(*) > 1;


SELECT
    Price_ID,
    COUNT(*) AS Duplicate_Count
FROM Market_Prices
GROUP BY Price_ID
HAVING COUNT(*) > 1;


SELECT
    Farmer_ID,
    COUNT(*) AS Duplicate_Count
FROM Farmers
GROUP BY Farmer_ID
HAVING COUNT(*) > 1;


SELECT
    Crop_ID,
    COUNT(*) AS Duplicate_Count
FROM Crops
GROUP BY Crop_ID
HAVING COUNT(*) > 1;


SELECT
    Market_ID,
    COUNT(*) AS Duplicate_Count
FROM Markets
GROUP BY Market_ID
HAVING COUNT(*) > 1;



