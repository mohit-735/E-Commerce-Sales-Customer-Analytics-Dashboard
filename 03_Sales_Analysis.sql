-- Task 01: Monthly Sales Trend Analysis
-- Business Purpose: Analyse monthly revenue trends.

SELECT
    Invoice_Year,
    Invoice_Month,
    Invoice_YearMonth,
    COUNT(DISTINCT Invoice) AS Total_Orders,
    SUM(Quantity) AS Total_Units_Sold,
    SUM(Sales_Amount) AS Monthly_Sales
FROM dbo.Fact_Sales
WHERE Transaction_Category = 'Regular Transaction'
GROUP BY
    Invoice_Year,
    Invoice_Month,
    Invoice_YearMonth
ORDER BY
    Invoice_Year,
    Invoice_Month;


-- Task 02: Year-over-Year Sales Growth
-- Business Purpose: Compare monthly sales with the same month last year.

WITH Monthly_Sales AS
(
    SELECT
        Invoice_Year,
        Invoice_Month,
        SUM(Sales_Amount) AS Total_Sales
    FROM dbo.Fact_Sales
    WHERE Transaction_Category = 'Regular Transaction'
    GROUP BY
        Invoice_Year,
        Invoice_Month
)
SELECT
    Invoice_Year,
    Invoice_Month,
    Total_Sales,
    LAG(Total_Sales, 12) OVER (
        ORDER BY Invoice_Year, Invoice_Month
    ) AS Previous_Year_Sales,
    ROUND(
        (Total_Sales - LAG(Total_Sales, 12) OVER (
            ORDER BY Invoice_Year, Invoice_Month
        )) * 100.0
        / NULLIF(LAG(Total_Sales, 12) OVER (
            ORDER BY Invoice_Year, Invoice_Month
        ), 0),
        2
    ) AS YoY_Growth_Percentage
FROM Monthly_Sales
ORDER BY
    Invoice_Year,
    Invoice_Month;



-- Task 03: Quarterly Sales Analysis
-- Business Purpose: Analyse sales performance by quarter.

SELECT
    Invoice_Year,
    DATEPART(QUARTER, InvoiceDate) AS Sales_Quarter,
    COUNT(DISTINCT Invoice) AS Total_Orders,
    SUM(Quantity) AS Total_Units_Sold,
    SUM(Sales_Amount) AS Quarterly_Sales
FROM dbo.Fact_Sales
WHERE Transaction_Category = 'Regular Transaction'
GROUP BY
    Invoice_Year,
    DATEPART(QUARTER, InvoiceDate)
ORDER BY
    Invoice_Year,
    Sales_Quarter;



-- Task 04: Monthly Order Trend
-- Business Purpose: Analyse monthly order volume.

SELECT
    Invoice_Year,
    Invoice_Month,
    Invoice_YearMonth,
    COUNT(DISTINCT Invoice) AS Total_Orders
FROM dbo.Fact_Sales
WHERE Transaction_Category = 'Regular Transaction'
GROUP BY
    Invoice_Year,
    Invoice_Month,
    Invoice_YearMonth
ORDER BY
    Invoice_Year,
    Invoice_Month;



-- Task 05: Weekday vs Weekend Sales
-- Business Purpose: Compare weekday and weekend performance.

SELECT
    CASE
        WHEN DATENAME(WEEKDAY, InvoiceDate)
             IN ('Saturday', 'Sunday')
        THEN 'Weekend'
        ELSE 'Weekday'
    END AS Day_Type,

    COUNT(DISTINCT Invoice) AS Total_Orders,
    SUM(Quantity) AS Total_Units_Sold,
    SUM(Sales_Amount) AS Total_Sales

FROM dbo.Fact_Sales
WHERE Transaction_Category = 'Regular Transaction'
GROUP BY
    CASE
        WHEN DATENAME(WEEKDAY, InvoiceDate)
             IN ('Saturday', 'Sunday')
        THEN 'Weekend'
        ELSE 'Weekday'
    END
ORDER BY Day_Type;


-- Task 06: Day-wise Sales Performance
-- Business Purpose: Compare sales across days of the week.

SELECT
    DATENAME(WEEKDAY, InvoiceDate) AS Day_Name,
    DATEPART(WEEKDAY, InvoiceDate) AS Day_Number,
    COUNT(DISTINCT Invoice) AS Total_Orders,
    SUM(Quantity) AS Total_Units_Sold,
    SUM(Sales_Amount) AS Total_Sales

FROM dbo.Fact_Sales
WHERE Transaction_Category = 'Regular Transaction'
GROUP BY
    DATENAME(WEEKDAY, InvoiceDate),
    DATEPART(WEEKDAY, InvoiceDate)
ORDER BY
    Day_Number;


-- Task 07: Hourly Sales Analysis
-- Business Purpose: Identify high-performing transaction hours.

SELECT
    DATEPART(HOUR, InvoiceDate) AS Sales_Hour,
    COUNT(DISTINCT Invoice) AS Total_Orders,
    SUM(Quantity) AS Total_Units_Sold,
    SUM(Sales_Amount) AS Total_Sales
FROM dbo.Fact_Sales
WHERE Transaction_Category = 'Regular Transaction'
GROUP BY
    DATEPART(HOUR, InvoiceDate)
ORDER BY
    Sales_Hour;



-- Task 08: Peak Sales Period Analysis
-- Business Purpose: Rank months based on sales performance.

WITH Monthly_Sales AS
(
    SELECT
        Invoice_Year,
        Invoice_Month,
        Invoice_YearMonth,
        COUNT(DISTINCT Invoice) AS Total_Orders,
        SUM(Sales_Amount) AS Total_Sales
    FROM dbo.Fact_Sales
    WHERE Transaction_Category = 'Regular Transaction'
    GROUP BY
        Invoice_Year,
        Invoice_Month,
        Invoice_YearMonth
)

SELECT
    Invoice_Year,
    Invoice_Month,
    Invoice_YearMonth,
    Total_Orders,
    Total_Sales,

    DENSE_RANK() OVER (
        ORDER BY Total_Sales DESC
    ) AS Sales_Rank

FROM Monthly_Sales
ORDER BY Sales_Rank;




-- Task 09: Top and Bottom Performing Products

-- Top 10 Products
SELECT TOP 10
    StockCode,
    MAX(Description) AS Product_Name,
    SUM(Quantity) AS Total_Units_Sold,
    SUM(Sales_Amount) AS Total_Sales
FROM dbo.Fact_Sales
WHERE Transaction_Category = 'Regular Transaction'
GROUP BY StockCode
ORDER BY Total_Sales DESC;




-- Task 10: Country-wise Sales Trend Analysis

SELECT
    Country,
    Invoice_Year,
    COUNT(DISTINCT Invoice) AS Total_Orders,
    SUM(Sales_Amount) AS Total_Sales
FROM dbo.Fact_Sales
WHERE Transaction_Category = 'Regular Transaction'
GROUP BY
    Country,
    Invoice_Year
ORDER BY
    Country,
    Invoice_Year;



-- Task 11: Country-wise Order and AOV Analysis

SELECT
    Country,
    COUNT(DISTINCT Invoice) AS Total_Orders,
    SUM(Sales_Amount) AS Total_Sales,
    SUM(Sales_Amount) / COUNT(DISTINCT Invoice) AS Average_Order_Value
FROM dbo.Fact_Sales
WHERE Transaction_Category = 'Regular Transaction'
GROUP BY Country
ORDER BY Average_Order_Value DESC;



-- Task 12: Country-wise Sales Growth Analysis

SELECT
    Country,
    SUM(CASE WHEN Invoice_Year = 2010
             THEN Sales_Amount ELSE 0 END) AS Sales_2010,

    SUM(CASE WHEN Invoice_Year = 2011
             THEN Sales_Amount ELSE 0 END) AS Sales_2011,

    ROUND(
        (
            SUM(CASE WHEN Invoice_Year = 2011
                     THEN Sales_Amount ELSE 0 END)
            -
            SUM(CASE WHEN Invoice_Year = 2010
                     THEN Sales_Amount ELSE 0 END)
        ) * 100.0
        /
        NULLIF(
            SUM(CASE WHEN Invoice_Year = 2010
                     THEN Sales_Amount ELSE 0 END), 0
        ),
        2
    ) AS Sales_Growth_Percentage

FROM dbo.Fact_Sales
WHERE Transaction_Category = 'Regular Transaction'
  AND Invoice_Year IN (2010, 2011)
GROUP BY Country
ORDER BY Sales_Growth_Percentage DESC;





-- Task 13: Country Sales Performance Summary

SELECT
    Country,
    COUNT(DISTINCT Invoice) AS Total_Orders,
    SUM(Sales_Amount) AS Total_Sales,

    SUM(Sales_Amount) /
        COUNT(DISTINCT Invoice) AS Average_Order_Value,

    ROUND(
        SUM(Sales_Amount) * 100.0 /
        SUM(SUM(Sales_Amount)) OVER (),
        2
    ) AS Sales_Contribution_Percentage

FROM dbo.Fact_Sales
WHERE Transaction_Category = 'Regular Transaction'
GROUP BY Country
ORDER BY Total_Sales DESC;
---------------------------------------------------------------------