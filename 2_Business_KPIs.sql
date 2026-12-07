-- KPI 1: Total Gross Sales
-- Business Purpose: Calculate sales generated from regular transactions.

USE Ecommerce_Sales_Analytics;
SELECT
    SUM(Sales_Amount) AS Total_Gross_Sales
FROM dbo.Fact_Sales
WHERE Transaction_Category = 'Regular Transaction';


-- KPI 2: Total Orders
-- Business Purpose: Count unique regular sales invoices.

SELECT
    COUNT(DISTINCT Invoice) AS Total_Orders
FROM dbo.Fact_Sales
WHERE Transaction_Category = 'Regular Transaction';


-- KPI 3: Average Order Value
-- Business Purpose: Calculate average sales value per regular order.

SELECT
    SUM(Sales_Amount) /
    COUNT(DISTINCT Invoice) AS Average_Order_Value
FROM dbo.Fact_Sales
WHERE Transaction_Category = 'Regular Transaction';


-- KPI 4: Total Units Sold
-- Business Purpose: Calculate the total quantity sold through regular transactions.

SELECT
    SUM(Quantity) AS Total_Units_Sold
FROM dbo.Fact_Sales
WHERE Transaction_Category = 'Regular Transaction';

-- KPI 5: Total Cancelled Orders
-- Business Purpose: Count unique cancelled invoices.

SELECT
    COUNT(DISTINCT Invoice) AS Total_Cancelled_Orders
FROM dbo.Fact_Sales
WHERE Transaction_Category = 'Cancellation';



-- KPI 6: Cancellation Value
-- Business Purpose: Calculate the total value of cancellation records.

SELECT
    SUM(Sales_Amount) AS Total_Cancellation_Value
FROM dbo.Fact_Sales
WHERE Transaction_Category = 'Cancellation';


-- Business Purpose: Verify how cancelled transactions
-- are represented in the dataset.

SELECT TOP 10
    Invoice,
    StockCode,
    Quantity,
    Price,
    Sales_Amount
FROM dbo.Fact_Sales
WHERE Transaction_Category = 'Cancellation'
ORDER BY InvoiceDate DESC;


-- KPI 7: Cancellation Rate
-- Business Purpose: Measure the proportion of regular and
-- cancelled invoices that were cancellations.

SELECT
    COUNT(DISTINCT CASE
        WHEN Transaction_Category = 'Cancellation'
        THEN Invoice
    END) * 100.0
    /
    COUNT(DISTINCT Invoice) AS Cancellation_Rate_Percentage
FROM dbo.Fact_Sales
WHERE Transaction_Category IN
(
    'Regular Transaction',
);


-- KPI 7: Cancellation Rate
-- Business Purpose: Calculate the percentage of cancelled orders.

SELECT
    COUNT(DISTINCT CASE
        WHEN Transaction_Category = 'Cancellation'
        THEN Invoice
    END) * 100.0
    / COUNT(DISTINCT Invoice) AS Cancellation_Rate
FROM dbo.Fact_Sales
WHERE Transaction_Category IN
    ('Regular Transaction', 'Cancellation');




-- KPI 8: Sales After Cancellation Reversals
-- Business Purpose: Deduct cancellation value from regular sales.

SELECT
    SUM(CASE
        WHEN Transaction_Category = 'Regular Transaction'
        THEN Sales_Amount
        ELSE 0
    END)
    +
    SUM(CASE
        WHEN Transaction_Category = 'Cancellation'
        THEN Sales_Amount
        ELSE 0
    END) AS Sales_After_Cancellations
FROM dbo.Fact_Sales;


-- KPI 9: Annual Sales Performance
-- Business Purpose: Compare regular sales across years.

SELECT
    Invoice_Year,
    SUM(Sales_Amount) AS Total_Sales
FROM dbo.Fact_Sales
WHERE Transaction_Category = 'Regular Transaction'
GROUP BY Invoice_Year
ORDER BY Invoice_Year;


-- KPI 9: Annual Sales Performance
-- Business Purpose: Compare regular sales across years.

SELECT
    Invoice_Year,
    SUM(Sales_Amount) AS Total_Sales
FROM dbo.Fact_Sales
WHERE Transaction_Category = 'Regular Transaction'
GROUP BY Invoice_Year
ORDER BY Invoice_Year;


-- KPI 10: Monthly Sales Performance
-- Business Purpose: Track regular sales month by month.

SELECT
    Invoice_YearMonth,
    SUM(Sales_Amount) AS Monthly_Sales
FROM dbo.Fact_Sales
WHERE Transaction_Category = 'Regular Transaction'
GROUP BY Invoice_YearMonth
ORDER BY Invoice_YearMonth;

-- KPI 11: Sales by Country
-- Business Purpose: Identify countries contributing the most sales.

SELECT TOP 10
    Country,
    SUM(Sales_Amount) AS Total_Sales
FROM dbo.Fact_Sales
WHERE Transaction_Category = 'Regular Transaction'
GROUP BY Country
ORDER BY Total_Sales DESC;




-- KPI 11: Top 10 Countries by Sales
-- Business Purpose: Identify the highest-revenue markets.
--Management wants to identify the top 10 countries contributing the highest sales.

SELECT TOP 10
    Country,
    SUM(Sales_Amount) AS Total_Sales
FROM dbo.Fact_Sales
WHERE Transaction_Category = 'Regular Transaction'
GROUP BY Country
ORDER BY Total_Sales DESC;


-- KPI 12: Top 10 Products by Sales
-- Business Purpose: Identify products contributing the highest sales.

SELECT TOP 10
    StockCode,
    Description,
    SUM(Sales_Amount) AS Total_Sales
FROM dbo.Fact_Sales
WHERE Transaction_Category = 'Regular Transaction'
GROUP BY
    StockCode,
    Description
ORDER BY
    Total_Sales DESC;



-- KPI 13: Top 10 Merchandise Products by Sales
-- Business Purpose: Identify the best-performing merchandise.

SELECT TOP 10
    StockCode,
    Description,
    SUM(Sales_Amount) AS Total_Sales
FROM dbo.Fact_Sales
WHERE Transaction_Category = 'Regular Transaction'
    AND StockCode NOT IN ('M', 'DOT', 'POST')
GROUP BY
    StockCode,
    Description
ORDER BY
    Total_Sales DESC;


-- KPI 14: Merchandise Product Ranking
-- Business Purpose: Rank merchandise based on total sales.

SELECT
    StockCode,
    Description,
    Total_Sales,
    DENSE_RANK() OVER (
        ORDER BY Total_Sales DESC
    ) AS Sales_Rank
FROM
(
    SELECT
        StockCode,
        Description,
        SUM(Sales_Amount) AS Total_Sales
    FROM dbo.Fact_Sales
    WHERE Transaction_Category = 'Regular Transaction'
        AND StockCode NOT IN ('M', 'DOT', 'POST')
    GROUP BY
        StockCode,
        Description
) AS Product_Sales
ORDER BY Sales_Rank;



-- KPI 15: Customer Sales Ranking
-- Business Purpose: Rank customers based on total purchase value.

-- Management requirement: Management wants to identify the highest-value customers based on their total purchase value.

SELECT
    Customer_ID,
    Total_Sales,
    RANK() OVER (
        ORDER BY Total_Sales DESC
    ) AS Customer_Rank
FROM
(
    SELECT
        Customer_ID,
        SUM(Sales_Amount) AS Total_Sales
    FROM dbo.Fact_Sales
    WHERE Transaction_Category = 'Regular Transaction'
        AND Customer_ID IS NOT NULL
    GROUP BY Customer_ID
) AS Customer_Sales
ORDER BY Customer_Rank;


--Management requirement: Management wants to identify the top customers in each country,
--rather than ranking all customers globally.

-- KPI 16: Customer Ranking Within Each Country
-- Business Purpose: Identify the highest-value customers in each country.

SELECT
    Country,
    Customer_ID,
    Total_Sales,
    DENSE_RANK() OVER (
        PARTITION BY Country
        ORDER BY Total_Sales DESC
    ) AS Country_Customer_Rank
FROM
(
    SELECT
        Country,
        Customer_ID,
        SUM(Sales_Amount) AS Total_Sales
    FROM dbo.Fact_Sales
    WHERE Transaction_Category = 'Regular Transaction'
        AND Customer_ID IS NOT NULL
    GROUP BY
        Country,
        Customer_ID
) AS Customer_Sales
ORDER BY
    Country,
    Country_Customer_Rank;


--Management requirement: Management wants to compare each
--month's sales with the previous month to understand sales movement.

-- Task 17: Month-over-Month Sales Comparison
-- Business Purpose: Compare monthly sales with the previous month.

SELECT
    Invoice_YearMonth,
    Monthly_Sales,
    LAG(Monthly_Sales) OVER (
        ORDER BY Invoice_YearMonth
    ) AS Previous_Month_Sales
FROM
(
    SELECT
        Invoice_YearMonth,
        SUM(Sales_Amount) AS Monthly_Sales
    FROM dbo.Fact_Sales
    WHERE Transaction_Category = 'Regular Transaction'
    GROUP BY Invoice_YearMonth
) AS Monthly_Data
ORDER BY Invoice_YearMonth;


--Management requirement: Management doesn't only want the sales difference. 
--They want to know the percentage increase or decrease compared with the previous month.

-- Task 18: Month-over-Month Sales Growth %
-- Business Purpose: Measure monthly sales growth or decline.

SELECT
    Invoice_YearMonth,
    Monthly_Sales,
    Previous_Month_Sales,
    ROUND(
        (Monthly_Sales - Previous_Month_Sales)
        * 100.0 / NULLIF(Previous_Month_Sales, 0),
        2
    ) AS MoM_Growth_Percentage
FROM
(
    SELECT
        Invoice_YearMonth,
        SUM(Sales_Amount) AS Monthly_Sales,
        LAG(SUM(Sales_Amount)) OVER (
            ORDER BY Invoice_YearMonth
        ) AS Previous_Month_Sales
    FROM dbo.Fact_Sales
    WHERE Transaction_Category = 'Regular Transaction'
    GROUP BY Invoice_YearMonth
) AS Monthly_Data
ORDER BY Invoice_YearMonth;


-- Task 19: Monthly Sales vs Next Month
-- Business Purpose: Compare current sales with the following month's sales.

SELECT
    Invoice_YearMonth,
    Monthly_Sales,
    LEAD(Monthly_Sales) OVER (
        ORDER BY Invoice_YearMonth
    ) AS Next_Month_Sales
FROM
(
    SELECT
        Invoice_YearMonth,
        SUM(Sales_Amount) AS Monthly_Sales
    FROM dbo.Fact_Sales
    WHERE Transaction_Category = 'Regular Transaction'
    GROUP BY Invoice_YearMonth
) AS Monthly_Data
ORDER BY Invoice_YearMonth;

-- Business requirement: Management wants to track cumulative sales from the beginning of the dataset to each month.

-- Task 20: Running Total of Monthly Sales
-- Business Purpose: Track cumulative sales over time.

SELECT
    Invoice_YearMonth,
    Monthly_Sales,
    SUM(Monthly_Sales) OVER (
        ORDER BY Invoice_YearMonth
        ROWS BETWEEN UNBOUNDED PRECEDING AND CURRENT ROW
    ) AS Running_Total_Sales
FROM
(
    SELECT
        Invoice_YearMonth,
        SUM(Sales_Amount) AS Monthly_Sales
    FROM dbo.Fact_Sales
    WHERE Transaction_Category = 'Regular Transaction'
    GROUP BY Invoice_YearMonth
) AS Monthly_Data
ORDER BY Invoice_YearMonth;


-- Task 21: Yearly Running Total of Sales
-- Business Purpose: Track cumulative sales separately for each year.

SELECT
    Invoice_Year,
    Invoice_YearMonth,
    Monthly_Sales,
    SUM(Monthly_Sales) OVER (
        PARTITION BY Invoice_Year
        ORDER BY Invoice_YearMonth
        ROWS BETWEEN UNBOUNDED PRECEDING AND CURRENT ROW
    ) AS Yearly_Running_Total
FROM
(
    SELECT
        Invoice_Year,
        Invoice_YearMonth,
        SUM(Sales_Amount) AS Monthly_Sales
    FROM dbo.Fact_Sales
    WHERE Transaction_Category = 'Regular Transaction'
    GROUP BY
        Invoice_Year,
        Invoice_YearMonth
) AS Monthly_Data
ORDER BY
    Invoice_Year,
    Invoice_YearMonth;


--Business requirement: Management wants to understand monthly sales performance alongside the number of orders received.

-- Task 22: Monthly Sales and Order Count
-- Business Purpose: Compare monthly revenue with order volume.

SELECT
    Invoice_YearMonth,
    COUNT(DISTINCT Invoice) AS Total_Orders,
    SUM(Sales_Amount) AS Monthly_Sales
FROM dbo.Fact_Sales
WHERE Transaction_Category = 'Regular Transaction'
GROUP BY Invoice_YearMonth
ORDER BY Invoice_YearMonth;


-- Task 23: Monthly Average Order Value
-- Business Purpose: Track average revenue generated per order each month.

SELECT
    Invoice_YearMonth,
    COUNT(DISTINCT Invoice) AS Total_Orders,
    SUM(Sales_Amount) AS Monthly_Sales,
    ROUND(
        SUM(Sales_Amount) / COUNT(DISTINCT Invoice),
        2
    ) AS Monthly_AOV
FROM dbo.Fact_Sales
WHERE Transaction_Category = 'Regular Transaction'
GROUP BY Invoice_YearMonth
ORDER BY Invoice_YearMonth;


-- Task 24: Yearly Sales Contribution
-- Business Purpose: Measure each year's share of total sales.

SELECT
    Invoice_Year,
    SUM(Sales_Amount) AS Yearly_Sales,
    ROUND(
        SUM(Sales_Amount) * 100.0 /
        SUM(SUM(Sales_Amount)) OVER (),
        2
    ) AS Sales_Contribution_Percentage
FROM dbo.Fact_Sales
WHERE Transaction_Category = 'Regular Transaction'
GROUP BY Invoice_Year
ORDER BY Invoice_Year;



-- Task 25: Country-wise Sales Contribution
-- Business Purpose: Analyse sales distribution across countries.

SELECT
    Country,
    SUM(Sales_Amount) AS Total_Sales,
    ROUND(
        SUM(Sales_Amount) * 100.0 /
        SUM(SUM(Sales_Amount)) OVER (),
        2
    ) AS Sales_Contribution_Percentage
FROM dbo.Fact_Sales
WHERE Transaction_Category = 'Regular Transaction'
GROUP BY Country
ORDER BY Total_Sales DESC;



-- Task 26: Country-wise Yearly Sales
-- Business Purpose: Compare sales across countries and years.

SELECT
    Country,
    Invoice_Year,
    SUM(Sales_Amount) AS Total_Sales
FROM dbo.Fact_Sales
WHERE Transaction_Category = 'Regular Transaction'
GROUP BY
    Country,
    Invoice_Year
ORDER BY
    Country,
    Invoice_Year;

--Business Requirement: The Sales Director wants to identify the
--top five revenue-generating countries separately for each year to understand which international markets contribute most to sales.

--Business Purpose: Rank countries within each year and identify the leading markets.

-- Task 27: Top 5 Countries by Sales for Each Year
-- Business Purpose: Identify the leading sales markets annually.

SELECT
    Country,
    Invoice_Year,
    Total_Sales,
    Country_Rank
FROM
(
    SELECT
        Country,
        Invoice_Year,
        SUM(Sales_Amount) AS Total_Sales,
        DENSE_RANK() OVER (
            PARTITION BY Invoice_Year
            ORDER BY SUM(Sales_Amount) DESC
        ) AS Country_Rank
    FROM dbo.Fact_Sales
    WHERE Transaction_Category = 'Regular Transaction'
    GROUP BY
        Country,
        Invoice_Year
) AS Country_Ranking
WHERE Country_Rank <= 5
ORDER BY
    Invoice_Year,
    Country_Rank;


-- Task 28: Product Sales Contribution
-- Business Purpose: Measure each product's share of merchandise sales.

SELECT
    StockCode,
    Description,
    SUM(Sales_Amount) AS Product_Sales,
    ROUND(
        SUM(Sales_Amount) * 100.0 /
        SUM(SUM(Sales_Amount)) OVER (),
        2
    ) AS Sales_Contribution_Percentage
FROM dbo.Fact_Sales
WHERE Transaction_Category = 'Regular Transaction'
    AND StockCode NOT IN ('M', 'DOT', 'POST')
GROUP BY
    StockCode,
    Description
ORDER BY Product_Sales DESC;


-- Task 29: Top 10 Products by Quantity Sold
-- Business Purpose: Identify products with the highest sales volume.

SELECT TOP 10
    StockCode,
    Description,
    SUM(Quantity) AS Total_Units_Sold,
    SUM(Sales_Amount) AS Total_Sales
FROM dbo.Fact_Sales
WHERE Transaction_Category = 'Regular Transaction'
    AND StockCode NOT IN ('M', 'DOT', 'POST')
GROUP BY
    StockCode,
    Description
ORDER BY Total_Units_Sold DESC;


-- Task 30: Average Selling Price by Product
-- Business Purpose: Analyse average selling price across products.

SELECT TOP 10
    StockCode,
    Description,
    SUM(Quantity) AS Total_Units_Sold,
    SUM(Sales_Amount) AS Total_Sales,
    ROUND(
        SUM(Sales_Amount) / NULLIF(SUM(Quantity), 0),
        2
    ) AS Average_Selling_Price
FROM dbo.Fact_Sales
WHERE Transaction_Category = 'Regular Transaction'
    AND StockCode NOT IN ('M', 'DOT', 'POST')
GROUP BY
    StockCode,
    Description
ORDER BY Total_Units_Sold DESC;


-- Task 31: Product Sales by Year
-- Business Purpose: Compare product revenue across years.

SELECT
    StockCode,
    Description,
    Invoice_Year,
    SUM(Quantity) AS Total_Units_Sold,
    SUM(Sales_Amount) AS Total_Sales
FROM dbo.Fact_Sales
WHERE Transaction_Category = 'Regular Transaction'
    AND StockCode NOT IN ('M', 'DOT', 'POST')
GROUP BY
    StockCode,
    Description,
    Invoice_Year
ORDER BY
    StockCode,
    Invoice_Year;