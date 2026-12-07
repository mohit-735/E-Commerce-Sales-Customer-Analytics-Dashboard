
-- 05_Advanced_Analytics.sql
-- Task 01: Monthly Sales Running Total

SELECT
    Invoice_Year,
    Invoice_Month,
    Invoice_YearMonth,
    SUM(Sales_Amount) AS Monthly_Sales,

    SUM(SUM(Sales_Amount)) OVER (
        PARTITION BY Invoice_Year
        ORDER BY Invoice_Month
        ROWS UNBOUNDED PRECEDING
    ) AS Running_Total_Sales

FROM dbo.Fact_Sales
WHERE Transaction_Category = 'Regular Transaction'
GROUP BY
    Invoice_Year,
    Invoice_Month,
    Invoice_YearMonth
ORDER BY
    Invoice_Year,
    Invoice_Month;



-- Task 02: Monthly Sales Growth Rate

WITH Monthly_Sales AS
(
    SELECT
        Invoice_Year,
        Invoice_Month,
        Invoice_YearMonth,
        SUM(Sales_Amount) AS Total_Sales
    FROM dbo.Fact_Sales
    WHERE Transaction_Category = 'Regular Transaction'
    GROUP BY
        Invoice_Year,
        Invoice_Month,
        Invoice_YearMonth
),
Sales_Growth AS
(
    SELECT
        Invoice_Year,
        Invoice_Month,
        Invoice_YearMonth,
        Total_Sales,

        LAG(Total_Sales) OVER (
            ORDER BY Invoice_Year, Invoice_Month
        ) AS Previous_Month_Sales

    FROM Monthly_Sales
)
SELECT
    Invoice_YearMonth,
    Total_Sales,
    Previous_Month_Sales,

    ROUND(
        (Total_Sales - Previous_Month_Sales)
        * 100.0 / NULLIF(Previous_Month_Sales, 0),
        2
    ) AS MoM_Growth_Percentage

FROM Sales_Growth
ORDER BY Invoice_Year, Invoice_Month;




-- Task 03: Product Sales Contribution Analysis

WITH Product_Sales AS
(
    SELECT
        StockCode,
        MAX(Description) AS Product_Name,
        SUM(Quantity) AS Total_Units_Sold,
        SUM(Sales_Amount) AS Total_Product_Sales
    FROM dbo.Fact_Sales
    WHERE Transaction_Category = 'Regular Transaction'
      AND StockCode NOT IN ('M', 'DOT', 'POST')
    GROUP BY StockCode
)
SELECT
    StockCode,
    Product_Name,
    Total_Units_Sold,
    Total_Product_Sales,

    ROUND(
        Total_Product_Sales * 100.0 /
        SUM(Total_Product_Sales) OVER (),
        2
    ) AS Sales_Contribution_Percentage

FROM Product_Sales
ORDER BY Total_Product_Sales DESC;



-- Task 04: Monthly Customer Purchase Trend

SELECT
    Invoice_Year,
    Invoice_Month,
    Invoice_YearMonth,

    COUNT(DISTINCT Customer_ID) AS Active_Customers,

    COUNT(DISTINCT Invoice) AS Total_Orders,

    SUM(Sales_Amount) AS Total_Sales

FROM dbo.Fact_Sales
WHERE Customer_ID IS NOT NULL
  AND Transaction_Category = 'Regular Transaction'

GROUP BY
    Invoice_Year,
    Invoice_Month,
    Invoice_YearMonth

ORDER BY
    Invoice_Year,
    Invoice_Month;


-- Task 05: Customer Sales Concentration Analysis

WITH Customer_Sales AS
(
    SELECT
        Customer_ID,
        COUNT(DISTINCT Invoice) AS Total_Orders,
        SUM(Sales_Amount) AS Total_Customer_Sales
    FROM dbo.Fact_Sales
    WHERE Customer_ID IS NOT NULL
      AND Transaction_Category = 'Regular Transaction'
    GROUP BY Customer_ID
)
SELECT TOP 10
    Customer_ID,
    Total_Orders,
    Total_Customer_Sales,

    ROUND(
        Total_Customer_Sales * 100.0 /
        SUM(Total_Customer_Sales) OVER (),
        2
    ) AS Sales_Contribution_Percentage

FROM Customer_Sales
ORDER BY Total_Customer_Sales DESC;




-- Task 06: Sales Performance by Transaction Category

SELECT
    Transaction_Category,

    COUNT(*) AS Total_Transactions,

    COUNT(DISTINCT Invoice) AS Total_Invoices,

    SUM(Quantity) AS Total_Quantity,

    SUM(Sales_Amount) AS Total_Sales

FROM dbo.Fact_Sales

GROUP BY Transaction_Category

ORDER BY Total_Sales DESC;
---------------------------------------------
