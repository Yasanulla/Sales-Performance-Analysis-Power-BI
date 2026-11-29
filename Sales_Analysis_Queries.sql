
-- =========================
-- ROW COUNT
-- =========================
Select count(*) from store_ready;

-- =========================
-- NUll VALUE CHECK
-- =========================
SELECT 
SUM(CASE WHEN Row_ID IS NULL THEN 1 ELSE 0 END) AS null_row_id,
SUM(CASE WHEN Sales IS NULL THEN 1 ELSE 0 END) AS null_sales,
SUM(CASE WHEN Profit IS NULL THEN 1 ELSE 0 END) AS null_profit,
SUM(CASE WHEN Order_Date IS NULL THEN 1 ELSE 0 END) AS null_order_date,
SUM(CASE WHEN Ship_Date IS NULL THEN 1 ELSE 0 END) AS null_ship_date,
SUM(CASE WHEN Ship_Mode IS NULL THEN 1 ELSE 0 END) AS null_ship_mode,
SUM(CASE WHEN Customer_ID IS NULL THEN 1 ELSE 0 END) AS null_customer_id,
SUM(CASE WHEN Customer_Name IS NULL THEN 1 ELSE 0 END) AS null_customer_name,
SUM(CASE WHEN Segment IS NULL THEN 1 ELSE 0 END) AS null_segment,
SUM(CASE WHEN Country IS NULL THEN 1 ELSE 0 END) AS null_country,
SUM(CASE WHEN City IS NULL THEN 1 ELSE 0 END) AS null_city
FROM store_ready;

SELECT
SUM(CASE WHEN Order_ID IS NULL THEN 1 ELSE 0 END) AS null_order_id
FROM store_ready;

SELECT
SUM(CASE WHEN State IS NULL THEN 1 ELSE 0 END) AS null_state,
SUM(CASE WHEN Postal_Code IS NULL THEN 1 ELSE 0 END) AS null_postal_code,
SUM(CASE WHEN Region IS NULL THEN 1 ELSE 0 END) AS null_region,
SUM(CASE WHEN Product_ID IS NULL THEN 1 ELSE 0 END) AS null_product_id,
SUM(CASE WHEN Category IS NULL THEN 1 ELSE 0 END) AS null_category,
SUM(CASE WHEN Sub_Category IS NULL THEN 1 ELSE 0 END) AS null_sub_category,
SUM(CASE WHEN Product_Name IS NULL THEN 1 ELSE 0 END) AS null_product_name,
SUM(CASE WHEN Quantity IS NULL THEN 1 ELSE 0 END) AS null_quantity,
SUM(CASE WHEN Discount IS NULL THEN 1 ELSE 0 END) AS null_discount
FROM store_ready;

-- =========================
-- CHANGING COLUMN NAME
-- =========================
Alter table store_ready 
Change `Order ID` Order_ID Varchar(50);

ALTER TABLE store_ready
CHANGE COLUMN `Order ID` TO Order_ID;

Alter table store_ready
CHANGE COLUMN `Order Date` to Order_Date,
CHANGE COLUMN `Row ID` to Row_ID,
CHANGE COLUMN `Ship Date` to Ship_Date,
CHANGE COLUMN `Ship Mode` to Ship_Mode,
CHANGE COLUMN `Customer ID` to Customer_ID,
CHANGE COLUMN `Postal Code` to Postal_Code,
CHANGE COLUMN `Product ID` to Product_ID,
CHANGE COLUMN `Sub-Category` to Sub_Category,
CHANGE COLUMN `Product Name` to Product_Name;

-- =========================
-- CHANGING DATA TYPE
-- =========================
UPDATE store_ready
SET Order_Date = STR_TO_DATE(Order_Date, '%m/%d/%Y');

UPDATE store_ready
SET Ship_Date = STR_TO_DATE(Ship_Date, '%m/%d/%Y');

 ALTER TABLE store_ready
 MODIFY Order_Date DATE,
 MODIFY Sales DECIMAL(10,2),
 MODIFY Profit DECIMAL(10,2),
 MODIFY Discount DECIMAL(4,2),
 MODIFY Ship_Date DATE,
 MODIFY Ship_Mode VARCHAR(100),
 MODIFY Customer_ID VARCHAR(100),
 MODIFY Customer_Name VARCHAR(100),
 MODIFY Segment VARCHAR(100),
 MODIFY State VARCHAR(100),
 MODIFY Region VARCHAR(100),
 MODIFY Product_ID VARCHAR(100);
 
 
ALTER TABLE store_ready
CHANGE COLUMN `Customer Name` TO Customer_Name;

-- =========================
-- DUPLICATE VALUE CHECK
-- =========================
#Duplicates (Showed some duplicate order_id's but it seems those are not duplicates it contains one order_id can have multiple products)
SELECT Order_ID, COUNT(*)
FROM store_ready
GROUP BY Order_ID
HAVING COUNT(*) >1;

# Result No Duplicates
SELECT 
Order_ID, Product_Name, Order_Date, Sales, Quantity, 
COUNT(*) AS duplicate_count
FROM store_ready
GROUP BY 
Order_ID, Product_Name, Order_Date, Sales, Quantity
HAVING COUNT(*) > 1;


# No duplicates.

SELECT * 
FROM store_ready
where Order_ID = 'US-2014-150119';

create table store_clean as
select distinct *
from store_ready;

select count(*)
from store_clean;


SELECT * FROM store_ready
where Sales;

SELECT * 
FROM store_ready
WHERE Discount < 0 OR Discount > 1;	

-- ==========================
-- TEXT STANDARTIZATION CHECK
-- ==========================
# Text Standartization
SELECT DISTINCT Category
FROM store_ready;


SELECT MIN(Order_Date), MAX(Order_Date)
FROM store_ready;

-- =========================
-- NEGATIVE VALUE CHECK
-- =========================
#Negative Check (No Negative Values)
SELECT * 
FROM store_ready
WHERE Sales <= 0;

SELECT * 
FROM store_ready
WHERE Quantity <= 0;

-- =========================
-- OUTLIERS
-- =========================
SELECT MIN(Sales), MAX(Sales)
FROM store_ready;

# min 0.444, max 22638, avg 234.418
SELECT 
    MIN(Sales) AS min_sales,
    MAX(Sales) AS max_sales,
    AVG(Sales) AS avg_sales
FROM store_ready;

-- =========================
-- TOP 10 HIGHEST SALES 
-- =========================
# Top 10 Highest Sales (1-2 rows near to max sales) Seems like outliers but not prooved with IQR method)
SELECT 
     Product_Name,
     Sales
 FROM store_ready
 ORDER BY Sales DESC
 LIMIT 10;
 

-- =========================
-- EDA
-- =========================
#Exploratory Data Analysis (EDA)

#1. Total Sales, Total Proft and Poft margin percent
SELECT 
     SUM(Sales) AS total_sales,
     SUM(Profit) AS total_proft,
     ROUND(SUM(Profit)/SUM(Sales) * 100, 2) AS profit_margin_percent
     FROM store_ready;

#2. Sales by Category (Technology gives more profit and Furniture are less profit)
SELECT 
     Category,
     SUM(Sales) AS total_sales,
     SUM(Profit) AS total_proft
FROM store_ready
GROUP BY Category
ORDER BY total_sales DESC;

#3. Sales by Region ( The West region is the strongest performer with the highest sales and profit and a 7% profit margin. East also performs strongly. The Central region is the weakest due to the lowest profit margin (4%), indicating possible discount pressure or low-margin products) 

SELECT 
     Region,
     SUM(Sales) AS total_sales,
     SUM(Profit) AS total_proft,
     ROUND(SUM(Profit)/SUM(Sales) * 100/ 2) AS profit_margin_percent
FROM store_ready
GROUP BY Region
ORDER BY total_sales DESC;

#4. Monthly Sales Trend

SELECT 
     YEAR(Order_Date) AS year,
     MONTH(Order_Date) AS month,
     SUM(Sales) AS monthly_sales
 FROM store_ready
 GROUP BY YEAR(Order_Date), MONTH(Order_Date)
 ORDER BY year,month;
 
#5. Top 10 Customers: 
select
	Customer_Name,
    sum(Sales) as total_sales
 from store_ready
 group by Customer_Name
 order by total_sales desc
 limit 10;
 
 
 # Check
 SELECT Product_ID
 FROM store_ready
 LIMIT 5;
 
 #6. Discount Impact on Profit (High Discounts Reduces Profit)
 SELECT 
      Discount,
      ROUND(AVG(Profit), 2) AS avg_profit
 FROM store_ready
 GROUP BY Discount
 ORDER BY Discount;
 
 #7. Loss-Making Products(Cubify and Lexmark etc)
	SELECT
         Product_Name,
         SUM(Profit) AS total_profit
    FROM store_ready
    Group by Product_Name
    HAVING total_profit < 0
    Order by total_profit;
    
 # Profit Aligned with Sales (12.45% Health Margin) *Retail healthy margin 10-20%
 SELECT 
	SUM(Sales) AS total_sales,
    SUM(Profit) AS total_profit,
    CONCAT(ROUND(SUM(Profit)/SUM(Sales)*100, 2), '%') 
    AS Profit_Margin_Percentage
 FROM store_ready;   
 
 
 
 # Discount Impact (15.52%) High discount impact
 SELECT
      AVG(Discount),
      SUM(Profit)
FROM store_ready;      

SELECT ROUND(AVG(Discount) *100, 2) AS Avg_Discount_Percentage
FROM store_ready;

# Profit by Discount Level ( *Founded When Discount Increases, profit decreased) *Over discounting problem
SELECT 
    Discount,
    SUM(Sales) AS Total_Sales,
    SUM(Profit) As Total_Profit
FROM store_ready
GROUP BY Discount
ORDER BY Discount;    

# Compare High vs Low Discount Groups ( HIgh Discount Impact) negative profit
SELECT
    CASE
       WHEN Discount < 0.1 THEN 'Low Discount'
       WHEN Discount BETWEEN 0.1 AND 0.2 THEN 'Medium Discount'
       ELSE 'High Discount'
	END AS Discount_Group,
    ROUND(SUM(Sales), 2) AS Total_Sales,
    ROUND(SUM(Profit), 2) AS Total_Profit,
    ROUND((SUM(Profit)/SUM(Sales)) * 100, 2) AS Profit_Margin_Percentage
FROM store_ready
GROUP BY Discount_Group; 
       
 # Cateory wise discount and Profit (Furniture Impact High discount and Low Profit)
 SELECT 
      Category,
      ROUND(AVG(Discount)*100, 2) AS AVG_Discount_Percentage,
      ROUND(SUM(Profit), 2) AS Total_Profit
  FROM store_ready
  GROUP BY Category;
	
  # Confirm the numbers (TS=733047.06, TP=16980.72, PMP= 2.32%, AVGDisc=17.44%)Furniture
  SELECT
       Category,
       ROUND(SUM(Sales), 2) AS Total_Sales,
       ROUND(SUM(Profit), 2) AS Total_Profit,
	   ROUND((SUM(Profit)/SUM(Sales)) * 100, 2) AS Profit_Margin_Percentage,
       ROUND(AVG(Discount)*100, 2) AS AVG_Discount_Percentage
 From store_ready
 GROUP BY Category;
    
 # Checking SUb-Category inside Furntire (Products with higher average discounts (Tables and Bookcases) are generating negative profit despite strong sales, indicating that excessive discounting is a major driver of losses.)
 # Furniture - Worst category
 # Tables and Book casess- Biggest loss  maker
 # AVG Discount(Tables) = 26.13% (Over discount driven loss)|
 # Avg Discount(Bookcases) = 21.11% (Above 20%) 
 SELECT
      Sub_Category,
      ROUND(SUM(Sales), 2) AS Total_Sales,
	  ROUND(SUM(Profit), 2) AS Total_Profit,
      ROUND(AVG(Discount)*100, 2) AS AVG_Discount_Percentage
 FROM store_ready
 WHERE Category = 'Furniture'
 GROUP BY Sub_Category
 ORDER BY Total_Profit;
 
 # Checking profit margin specifically for tables (PMP = -8.56% Confirmed)
 SELECT
      ROUND(SUM(Sales), 2) AS Total_Sales,
       ROUND(SUM(Profit), 2) AS Total_Profit,
	   ROUND((SUM(Profit)/SUM(Sales)) * 100, 2) AS Profit_Margin_Percentage
  FROM store_ready
  Where Sub_Category = 'Tables';
  
-- =========================
-- DROP IRRELEVANT COLUMNS
-- =========================
  
  SELECT Country, Count(*)
  From store_ready
  Group by Country;
SELECT COUNT(*) FROM `sample - superstore`

Drop Table store;

SELECT count(*) From store_clean;
SELECT * from store_clean;

CREATE TABLE store AS 
SELECT * 
FROM `sample - superstore`;

-- =========================
-- DISCOUNT VS PROFIT
-- =========================
# Compare discount vs Profit (when discount increases profit decreases)
select Discount, avg(Profit)
from store_ready
where Sub_Category in ('Tables', 'Bookcases')
group by Discount
order by Discount;

-- =========================
-- LOSS MAKING ORDERS
-- =========================
#Find Loss making Orders (312 orders were loss making mostly 15-70% discount range)
select * 
from store_ready
where profit < 0
and Sub_Category in ('Tables', 'Bookcases')
order by Discount desc;