USE Ecommerce_Sales_Analytics;
GO


-- Create cleaned e-commerce transaction table

CREATE TABLE dbo.Fact_Sales
(
    Invoice VARCHAR(20),
    StockCode VARCHAR(20),
    Description NVARCHAR(255),
    Quantity INT,
    InvoiceDate DATETIME2,
    Price DECIMAL(18,4),
    Customer_ID INT NULL,
    Country NVARCHAR(100),
    Invoice_Type VARCHAR(50),
    Quantity_Type VARCHAR(50),
    Transaction_Category VARCHAR(50),
    Sales_Amount DECIMAL(18,4),
    Invoice_Year SMALLINT,
    Invoice_Month TINYINT,
    Invoice_YearMonth VARCHAR(7)
);
GO

EXEC sp_help 'dbo.Fact_Sales';


USE Ecommerce_Sales_Analytics;
GO

SELECT
    TABLE_SCHEMA,
    TABLE_NAME
FROM INFORMATION_SCHEMA.TABLES
WHERE TABLE_TYPE = 'BASE TABLE';


SELECT
    COUNT(*) AS Total_Rows
FROM dbo.Fact_Sales;

SELECT
    COUNT(*) AS Total_Rows
FROM dbo.Online_Retail_II_Cleaned;


SELECT
    SUM(CASE WHEN Description IS NULL THEN 1 ELSE 0 END)
        AS Missing_Descriptions,

    SUM(CASE WHEN Customer_ID IS NULL THEN 1 ELSE 0 END)
        AS Missing_Customer_IDs
FROM dbo.Online_Retail_II_Cleaned;


/*SELECT
    COLUMN_NAME,
    DATA_TYPE
FROM INFORMATION_SCHEMA.COLUMNS
WHERE TABLE_NAME = 'Online_Retail_II_Cleaned'
ORDER BY ORDINAL_POSITION;*/



SELECT
    Transaction_Category,
    COUNT(*) AS Total_Records,
    SUM(Sales_Amount) AS Total_Sales
FROM dbo.Online_Retail_II_Cleaned
GROUP BY Transaction_Category
ORDER BY Transaction_Category;


SELECT
    SUM(Sales_Amount) AS Net_Line_Value
FROM dbo.Online_Retail_II_Cleaned;

SELECT
    COLUMN_NAME,
    DATA_TYPE
FROM INFORMATION_SCHEMA.COLUMNS
WHERE TABLE_NAME IN ('Fact_Sales', 'Online_Retail_II_Cleaned')
ORDER BY COLUMN_NAME, TABLE_NAME;

SELECT COUNT(*) AS Fact_Sales_Rows
FROM dbo.Fact_Sales;











INSERT INTO dbo.Fact_Sales
(
    Invoice, StockCode, Description, Quantity,
    InvoiceDate, Price, Customer_ID, Country,
    Invoice_Type, Quantity_Type, Transaction_Category,
    Sales_Amount, Invoice_Year, Invoice_Month, Invoice_YearMonth
)
SELECT
    s.Invoice, s.StockCode, s.Description, s.Quantity,
    s.InvoiceDate, s.Price, s.Customer_ID, s.Country,
    s.Invoice_Type, s.Quantity_Type, s.Transaction_Category,
    s.Sales_Amount, s.Invoice_Year, s.Invoice_Month,
    s.Invoice_YearMonth
FROM dbo.Online_Retail_II_Cleaned s
WHERE NOT EXISTS
(
    SELECT 1
    FROM dbo.Fact_Sales f
    WHERE f.Invoice = s.Invoice
      AND f.StockCode = s.StockCode
      AND f.InvoiceDate = s.InvoiceDate
      AND f.Quantity = s.Quantity
      AND f.Price = s.Price
      AND ISNULL(f.Customer_ID, -1) = ISNULL(s.Customer_ID, -1)
);


SELECT
    (SELECT COUNT(*) FROM dbo.Online_Retail_II_Cleaned)
        AS Source_Rows,

    (SELECT COUNT(*) FROM dbo.Fact_Sales)
        AS Fact_Rows;



SELECT
    COUNT(*) AS Total_Rows,
    COUNT(DISTINCT CONCAT(
        Invoice, '|',
        StockCode, '|',
        CONVERT(VARCHAR(30), InvoiceDate, 126), '|',
        Quantity, '|',
        Price, '|',
        ISNULL(CONVERT(VARCHAR(20), Customer_ID), 'NULL')
    )) AS Distinct_Records
FROM dbo.Fact_Sales;



SELECT
    Invoice,
    StockCode,
    InvoiceDate,
    Quantity,
    Price,
    Customer_ID,
    COUNT(*) AS Duplicate_Count
FROM dbo.Fact_Sales
GROUP BY
    Invoice,
    StockCode,
    InvoiceDate,
    Quantity,
    Price,
    Customer_ID
HAVING COUNT(*) > 1
ORDER BY Duplicate_Count DESC;


--Verify source table
SELECT
    Invoice,
    StockCode,
    InvoiceDate,
    Quantity,
    Price,
    Customer_ID,
    COUNT(*) AS Duplicate_Count
FROM dbo.Online_Retail_II_Cleaned
GROUP BY
    Invoice,
    StockCode,
    InvoiceDate,
    Quantity,
    Price,
    Customer_ID
HAVING COUNT(*) > 1;


-- Check exact row duplication

SELECT
    Invoice,
    StockCode,
    Description,
    Quantity,
    InvoiceDate,
    Price,
    Customer_ID,
    Country,
    Invoice_Type,
    Quantity_Type,
    Transaction_Category,
    Sales_Amount,
    Invoice_Year,
    Invoice_Month,
    Invoice_YearMonth,
    COUNT(*) AS Duplicate_Count
FROM dbo.Fact_Sales
GROUP BY
    Invoice,
    StockCode,
    Description,
    Quantity,
    InvoiceDate,
    Price,
    Customer_ID,
    Country,
    Invoice_Type,
    Quantity_Type,
    Transaction_Category,
    Sales_Amount,
    Invoice_Year,
    Invoice_Month,
    Invoice_YearMonth
HAVING COUNT(*) > 1;

