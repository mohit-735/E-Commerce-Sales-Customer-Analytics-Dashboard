-- Task 01: Customer Purchase Summary
use Ecommerce_Sales_Analytics
SELECT
    Customer_ID,
    COUNT(DISTINCT Invoice) AS Total_Orders,
    SUM(Quantity) AS Total_Units_Purchased,
    SUM(Sales_Amount) AS Total_Customer_Sales,
    MIN(InvoiceDate) AS First_Purchase_Date,
    MAX(InvoiceDate) AS Last_Purchase_Date
FROM dbo.Fact_Sales
WHERE
    Customer_ID IS NOT NULL
    AND Transaction_Category = 'Regular Transaction'
GROUP BY
    Customer_ID
ORDER BY
    Total_Customer_Sales DESC;

-- Task 02: Repeat vs One-Time Customer Analysis

SELECT
    CASE
        WHEN Total_Orders = 1
            THEN 'One-Time Customer'
        ELSE 'Repeat Customer'
    END AS Customer_Type,

    COUNT(Customer_ID) AS Total_Customers,
    SUM(Customer_Sales) AS Total_Customer_Sales

FROM
(
    SELECT
        Customer_ID,
        COUNT(DISTINCT Invoice) AS Total_Orders,
        SUM(Sales_Amount) AS Customer_Sales
    FROM dbo.Fact_Sales
    WHERE
        Customer_ID IS NOT NULL
        AND Transaction_Category = 'Regular Transaction'
    GROUP BY Customer_ID
) AS Customer_Summary

GROUP BY
    CASE
        WHEN Total_Orders = 1
            THEN 'One-Time Customer'
        ELSE 'Repeat Customer'
    END;

-- Task 03: Customer Recency Analysis

DECLARE @ReferenceDate DATE;

SELECT
    @ReferenceDate = MAX(CAST(InvoiceDate AS DATE))
FROM dbo.Fact_Sales
WHERE Transaction_Category = 'Regular Transaction';

SELECT
    Customer_ID,
    MAX(InvoiceDate) AS Last_Purchase_Date,
    DATEDIFF(
        DAY,
        MAX(CAST(InvoiceDate AS DATE)),
        @ReferenceDate
    ) AS Recency_Days
FROM dbo.Fact_Sales
WHERE
    Customer_ID IS NOT NULL
    AND Transaction_Category = 'Regular Transaction'
GROUP BY Customer_ID
ORDER BY Recency_Days ASC;


-- Top 10: Most Recently Active Customers

DECLARE @ReferenceDate DATE;

SELECT
    @ReferenceDate = MAX(CAST(InvoiceDate AS DATE))
FROM dbo.Fact_Sales
WHERE Transaction_Category = 'Regular Transaction';

SELECT TOP 10
    Customer_ID,
    MAX(InvoiceDate) AS Last_Purchase_Date,
    DATEDIFF(
        DAY,
        MAX(CAST(InvoiceDate AS DATE)),
        @ReferenceDate
    ) AS Recency_Days
FROM dbo.Fact_Sales
WHERE
    Customer_ID IS NOT NULL
    AND Transaction_Category = 'Regular Transaction'
GROUP BY Customer_ID
ORDER BY Recency_Days ASC;


-- Bottom 10: Least Recently Active Customers

-- Top 10: Most Recently Active Customers

DECLARE @ReferenceDate DATE;

SELECT
    @ReferenceDate = MAX(CAST(InvoiceDate AS DATE))
FROM dbo.Fact_Sales
WHERE Transaction_Category = 'Regular Transaction';

SELECT TOP 10
    Customer_ID,
    MAX(InvoiceDate) AS Last_Purchase_Date,
    DATEDIFF(
        DAY,
        MAX(CAST(InvoiceDate AS DATE)),
        @ReferenceDate
    ) AS Recency_Days
FROM dbo.Fact_Sales
WHERE
    Customer_ID IS NOT NULL
    AND Transaction_Category = 'Regular Transaction'
GROUP BY Customer_ID
ORDER BY Recency_Days ASC;


-- Bottom 10: Least Recently Active Customers

-- Top 10: Most Recently Active Customers

DECLARE @ReferenceDate DATE;

SELECT
    @ReferenceDate = MAX(CAST(InvoiceDate AS DATE))
FROM dbo.Fact_Sales
WHERE Transaction_Category = 'Regular Transaction';

SELECT TOP 10
    Customer_ID,
    MAX(InvoiceDate) AS Last_Purchase_Date,
    DATEDIFF(
        DAY,
        MAX(CAST(InvoiceDate AS DATE)),
        @ReferenceDate
    ) AS Recency_Days
FROM dbo.Fact_Sales
WHERE
    Customer_ID IS NOT NULL
    AND Transaction_Category = 'Regular Transaction'
GROUP BY Customer_ID
ORDER BY Recency_Days ASC;


-- Bottom 10: Least Recently Active Customers

SELECT TOP 10
    Customer_ID,
    MAX(InvoiceDate) AS Last_Purchase_Date,
    DATEDIFF(
        DAY,
        MAX(CAST(InvoiceDate AS DATE)),
        @ReferenceDate
    ) AS Recency_Days
FROM dbo.Fact_Sales
WHERE
    Customer_ID IS NOT NULL
    AND Transaction_Category = 'Regular Transaction'
GROUP BY Customer_ID
ORDER BY Recency_Days DESC;







-- Task 04: Customer Activity Segmentation

DECLARE @ReferenceDate DATE;

SELECT
    @ReferenceDate = MAX(CAST(InvoiceDate AS DATE))
FROM dbo.Fact_Sales
WHERE Transaction_Category = 'Regular Transaction';

SELECT
    Customer_Status,
    COUNT(*) AS Total_Customers
FROM
(
    SELECT
        Customer_ID,
        DATEDIFF(
            DAY,
            MAX(CAST(InvoiceDate AS DATE)),
            @ReferenceDate
        ) AS Recency_Days,

        CASE
            WHEN DATEDIFF(
                DAY,
                MAX(CAST(InvoiceDate AS DATE)),
                @ReferenceDate
            ) <= 90 THEN 'Active'

            WHEN DATEDIFF(
                DAY,
                MAX(CAST(InvoiceDate AS DATE)),
                @ReferenceDate
            ) <= 180 THEN 'At Risk'

            ELSE 'Inactive'
        END AS Customer_Status

    FROM dbo.Fact_Sales
    WHERE
        Customer_ID IS NOT NULL
        AND Transaction_Category = 'Regular Transaction'
    GROUP BY Customer_ID
) AS Customer_Recency

GROUP BY Customer_Status
ORDER BY
    CASE Customer_Status
        WHEN 'Active' THEN 1
        WHEN 'At Risk' THEN 2
        WHEN 'Inactive' THEN 3
    END;


-- Task 05: Customer Lifetime Sales Analysis

SELECT
    Customer_ID,
    COUNT(DISTINCT Invoice) AS Total_Orders,
    SUM(Sales_Amount) AS Lifetime_Sales,
    SUM(Sales_Amount) / COUNT(DISTINCT Invoice) AS Customer_AOV
FROM dbo.Fact_Sales
WHERE
    Customer_ID IS NOT NULL
    AND Transaction_Category = 'Regular Transaction'
GROUP BY Customer_ID
ORDER BY Lifetime_Sales DESC;






-- Task 06: RFM Customer Analysis - Base Metrics

DECLARE @ReferenceDate DATE;

SELECT
    @ReferenceDate = MAX(CAST(InvoiceDate AS DATE))
FROM dbo.Fact_Sales
WHERE Transaction_Category = 'Regular Transaction';

SELECT
    Customer_ID,

    DATEDIFF(
        DAY,
        MAX(CAST(InvoiceDate AS DATE)),
        @ReferenceDate
    ) AS Recency,

    COUNT(DISTINCT Invoice) AS Frequency,

    SUM(Sales_Amount) AS Monetary

FROM dbo.Fact_Sales
WHERE
    Customer_ID IS NOT NULL
    AND Transaction_Category = 'Regular Transaction'
GROUP BY Customer_ID
ORDER BY Monetary DESC;



-- RFM

-- Task 07: RFM Scoring and Customer Segmentation

    

-- Task 07: RFM Scoring and Customer Segmentation

DECLARE @ReferenceDate DATE;

SELECT
    @ReferenceDate = MAX(CAST(InvoiceDate AS DATE))
FROM dbo.Fact_Sales
WHERE Transaction_Category = 'Regular Transaction';

WITH RFM AS
(
    SELECT
        Customer_ID,
        DATEDIFF(
            DAY,
            MAX(CAST(InvoiceDate AS DATE)),
            @ReferenceDate
        ) AS Recency,
        COUNT(DISTINCT Invoice) AS Frequency,
        SUM(Sales_Amount) AS Monetary
    FROM dbo.Fact_Sales
    WHERE
        Customer_ID IS NOT NULL
        AND Transaction_Category = 'Regular Transaction'
    GROUP BY Customer_ID
),
RFM_Scores AS
(
    SELECT
        Customer_ID,
        Recency,
        Frequency,
        Monetary,
        NTILE(5) OVER (ORDER BY Recency DESC) AS R_Score,
        NTILE(5) OVER (ORDER BY Frequency ASC) AS F_Score,
        NTILE(5) OVER (ORDER BY Monetary ASC) AS M_Score
    FROM RFM
)
SELECT
    Customer_ID,
    Recency,
    Frequency,
    Monetary,
    R_Score,
    F_Score,
    M_Score,
    CASE
        WHEN R_Score = 5 AND F_Score >= 4 AND M_Score >= 4
            THEN 'Champions'
        WHEN R_Score >= 3 AND F_Score >= 4
            THEN 'Loyal Customers'
        WHEN R_Score = 5
            THEN 'Recent Customers'
        WHEN R_Score <= 2 AND F_Score >= 3
            THEN 'At Risk'
        WHEN R_Score <= 2
            THEN 'Need Attention'
        ELSE 'Regular Customers'
    END AS Customer_Segment
FROM RFM_Scores
ORDER BY Monetary DESC;



-- RFM Segment-wise Customer Count

DECLARE @ReferenceDate DATE;

SELECT
    @ReferenceDate = MAX(CAST(InvoiceDate AS DATE))
FROM dbo.Fact_Sales
WHERE Transaction_Category = 'Regular Transaction';

WITH RFM AS
(
    SELECT
        Customer_ID,
        DATEDIFF(DAY, MAX(CAST(InvoiceDate AS DATE)), @ReferenceDate) AS Recency,
        COUNT(DISTINCT Invoice) AS Frequency,
        SUM(Sales_Amount) AS Monetary
    FROM dbo.Fact_Sales
    WHERE Customer_ID IS NOT NULL
      AND Transaction_Category = 'Regular Transaction'
    GROUP BY Customer_ID
),
RFM_Scores AS
(
    SELECT
        Customer_ID,
        NTILE(5) OVER (ORDER BY Recency DESC) AS R_Score,
        NTILE(5) OVER (ORDER BY Frequency ASC) AS F_Score,
        NTILE(5) OVER (ORDER BY Monetary ASC) AS M_Score
    FROM RFM
),
Customer_Segments AS
(
    SELECT
        CASE
            WHEN R_Score = 5 AND F_Score >= 4 AND M_Score >= 4 THEN 'Champions'
            WHEN R_Score >= 3 AND F_Score >= 4 THEN 'Loyal Customers'
            WHEN R_Score = 5 THEN 'Recent Customers'
            WHEN R_Score <= 2 AND F_Score >= 3 THEN 'At Risk'
            WHEN R_Score <= 2 THEN 'Need Attention'
            ELSE 'Regular Customers'
        END AS Customer_Segment
    FROM RFM_Scores
)
SELECT
    Customer_Segment,
    COUNT(*) AS Total_Customers
FROM Customer_Segments
GROUP BY Customer_Segment
ORDER BY Total_Customers DESC;


------------------------------------------------------------------------------