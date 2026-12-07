-- ============= STORE PROCEDURE ==============


CREATE PROCEDURE dbo.usp_Get_Monthly_Sales_Report
    @Year INT,
    @Month INT
AS
BEGIN
    SET NOCOUNT ON;

    SELECT
        Invoice_Year,
        Invoice_Month,
        Total_Orders,
        Units_Sold,
        Gross_Sales,
        Cancellation_Value,
        Sales_After_Cancellations
    FROM dbo.vw_Monthly_Sales_Summary
    WHERE
        Invoice_Year = @Year
        AND Invoice_Month = @Month;
END;


EXEC dbo.usp_Get_Monthly_Sales_Report
    @Year = 2011,
    @Month = 1;


EXEC sp_helpindex 'dbo.Fact_Sales';



SELECT
    name AS Index_Name,
    type_desc AS Index_Type,
    is_primary_key,
    is_unique
FROM sys.indexes
WHERE object_id = OBJECT_ID('dbo.Fact_Sales');



SET STATISTICS IO ON;
SET STATISTICS TIME ON;

SELECT
    Invoice,
    Customer_ID,
    InvoiceDate,
    Sales_Amount
FROM dbo.Fact_Sales
WHERE Customer_ID = 18102;

SET STATISTICS IO OFF;
SET STATISTICS TIME OFF;







CREATE NONCLUSTERED INDEX IX_Fact_Sales_Customer_ID
ON dbo.Fact_Sales (Customer_ID);


-- ============ Final Database Validation ========

SELECT
    name AS Object_Name,
    type_desc AS Object_Type
FROM sys.objects
WHERE name IN (
    'vw_Monthly_Sales_Summary',
    'vw_Customer_Sales_Summary',
    'vw_Product_Sales_Summary',
    'usp_Get_Monthly_Sales_Report'
)
ORDER BY type_desc, name;



EXEC sp_helpindex 'dbo.Fact_Sales';