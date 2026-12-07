CREATE VIEW dbo.vw_Monthly_Sales_Summary
AS
SELECT
    Invoice_Year,
    Invoice_Month,

    COUNT(DISTINCT CASE
        WHEN Transaction_Category = 'Regular Transaction'
        THEN Invoice
    END) AS Total_Orders,

    SUM(CASE
        WHEN Transaction_Category = 'Regular Transaction'
        THEN Quantity
        ELSE 0
    END) AS Units_Sold,

    SUM(CASE
        WHEN Transaction_Category = 'Regular Transaction'
        THEN Sales_Amount
        ELSE 0
    END) AS Gross_Sales,

    SUM(CASE
        WHEN Transaction_Category = 'Cancellation'
        THEN Sales_Amount
        ELSE 0
    END) AS Cancellation_Value,

    SUM(CASE
        WHEN Transaction_Category IN
            ('Regular Transaction', 'Cancellation')
        THEN Sales_Amount
        ELSE 0
    END) AS Sales_After_Cancellations

FROM dbo.Fact_Sales
GROUP BY
    Invoice_Year,
    Invoice_Month;



SELECT *
FROM dbo.vw_Monthly_Sales_Summary
ORDER BY Invoice_Year, Invoice_Month;




--------------


CREATE VIEW dbo.vw_Customer_Sales_Summary
AS
SELECT
    Customer_ID,

    COUNT(DISTINCT Invoice) AS Total_Orders,

    SUM(Quantity) AS Total_Quantity,

    SUM(Sales_Amount) AS Total_Customer_Sales,

    SUM(Sales_Amount) /
        NULLIF(COUNT(DISTINCT Invoice), 0) AS Average_Order_Value

FROM dbo.Fact_Sales
WHERE
    Customer_ID IS NOT NULL
    AND Transaction_Category = 'Regular Transaction'

GROUP BY
    Customer_ID;


select Top 10 * 
from dbo.vw_Customer_Sales_Summary
order by Total_Customer_Sales DESC;
-----------------------------------------


CREATE VIEW dbo.vw_Product_Sales_Summary
AS
SELECT
    StockCode,
    MAX(Description) AS Product_Description,

    SUM(Quantity) AS Total_Units_Sold,

    COUNT(DISTINCT Invoice) AS Total_Orders,

    SUM(Sales_Amount) AS Total_Product_Sales,

    SUM(Sales_Amount) /
        NULLIF(SUM(Quantity), 0) AS Average_Selling_Price

FROM dbo.Fact_Sales
WHERE
    Transaction_Category = 'Regular Transaction'
    AND StockCode NOT IN ('M', 'DOT', 'POST')

GROUP BY
    StockCode;




Select Top 10 * 
from dbo.vw_Product_Sales_Summary
Order by Total_Product_Sales 
desc;