USE [project];

-- Check datatypes of columns in ZomatoData1
SELECT COLUMN_NAME, DATA_TYPE 
FROM INFORMATION_SCHEMA.COLUMNS 
WHERE TABLE_NAME = 'ZomatoData1';

-- List distinct table catalogs and table names
SELECT DISTINCT TABLE_CATALOG, TABLE_NAME FROM INFORMATION_SCHEMA.COLUMNS;

-- View all columns' info
SELECT * FROM INFORMATION_SCHEMA.COLUMNS;

-- Preview records
SELECT * FROM [dbo].[ZomatoData1];

-- Checking for duplicate RestaurantID
SELECT [RestaurantID], COUNT([RestaurantID]) AS cnt
FROM [dbo].[ZomatoData1]
GROUP BY [RestaurantID]
ORDER BY cnt DESC;

-- Preview country reference table
SELECT * FROM ZOMATO_COUNTRY;

-- Remove unwanted rows based on incorrect CountryCode values
DELETE FROM [dbo].[ZomatoData1] 
WHERE [CountryCode] IN (' Bar',' Grill',' Bakers & More"',' Chowringhee Lane"',' Grill & Bar"',' Chinese');

-- Remove row with specific RestaurantID
DELETE FROM [dbo].[ZomatoData1] 
WHERE [RestaurantID] = '18306543';

-- Check after deletion
SELECT * FROM [dbo].[ZomatoData1];

-- Add and update country name from country code
ALTER TABLE [dbo].[ZomatoData1] ADD COUNTRY_NAME VARCHAR(50);

UPDATE [dbo].[ZomatoData1]
SET COUNTRY_NAME = B.COUNTRY
FROM [dbo].[ZomatoData1] A
JOIN [dbo].[ZOMATO_COUNTRY] B ON A.[CountryCode] = B.[COUNTRYCODE];

-- Fix city names containing '?'
UPDATE [dbo].[ZomatoData1]
SET [City] = REPLACE(City, '?', 'i')
WHERE City LIKE '%?%';

-- Count restaurants per city and country
SELECT [COUNTRY_NAME], CITY, COUNT([City]) AS TOTAL_REST
FROM [dbo].[ZomatoData1]
GROUP BY [COUNTRY_NAME], CITY
ORDER BY [COUNTRY_NAME], CITY, TOTAL_REST DESC;

-- Rolling count for locality in India
SELECT CITY, [Locality], COUNT([Locality]) AS COUNT_LOCALITY,
       SUM(COUNT([Locality])) OVER (PARTITION BY [City] ORDER BY CITY, [Locality]) AS ROLL_COUNT
FROM [dbo].[ZomatoData1]
WHERE [COUNTRY_NAME] = 'INDIA'
GROUP BY [Locality], CITY
ORDER BY CITY, COUNT_LOCALITY DESC;

-- Drop unnecessary columns
ALTER TABLE [dbo].[ZomatoData1] DROP COLUMN IF EXISTS [Address];
ALTER TABLE [dbo].[ZomatoData1] DROP COLUMN IF EXISTS [LocalityVerbose];
ALTER TABLE [dbo].[ZomatoData1] DROP COLUMN IF EXISTS [Switch_to_order_menu];

-- Check NULL or blank cuisines
SELECT [Cuisines], COUNT(*) AS cnt 
FROM [dbo].[ZomatoData1]
WHERE [Cuisines] IS NULL OR LTRIM(RTRIM([Cuisines])) = ''
GROUP BY [Cuisines]
ORDER BY cnt DESC;

-- Distinct currencies
SELECT [Currency], COUNT(*) AS cnt
FROM [dbo].[ZomatoData1]
GROUP BY [Currency]
ORDER BY cnt DESC;

-- DISTINCT yes/no columns check
SELECT DISTINCT([Has_Table_booking]) FROM [dbo].[ZomatoData1];
SELECT DISTINCT([Has_Online_delivery]) FROM [dbo].[ZomatoData1];
SELECT DISTINCT([Is_delivering_now]) FROM [dbo].[ZomatoData1];

-- Change 'Votes' to INT
ALTER TABLE [dbo].[ZomatoData1] ALTER COLUMN [Votes] INT;

-- Stats on votes
SELECT MIN(CAST([Votes] AS INT)) AS MIN_VT,
       AVG(CAST([Votes] AS INT)) AS AVG_VT,
       MAX(CAST([Votes] AS INT)) AS MAX_VT
FROM [dbo].[ZomatoData1];

-- Change Average_Cost_for_two to FLOAT
ALTER TABLE [dbo].[ZomatoData1] ALTER COLUMN [Average_Cost_for_two] FLOAT;

-- Currency-wise cost stats
SELECT [Currency], 
       MIN(CAST([Average_Cost_for_two] AS INT)) AS MIN_CST,
       AVG(CAST([Average_Cost_for_two] AS INT)) AS AVG_CST,
       MAX(CAST([Average_Cost_for_two] AS INT)) AS MAX_CST
FROM [dbo].[ZomatoData1]
GROUP BY [Currency];

-- Change Rating column type to DECIMAL
ALTER TABLE [dbo].[ZomatoData1] ALTER COLUMN [Rating] DECIMAL;

-- Rating stats
SELECT MIN([Rating]) AS MIN_RATING,
       ROUND(AVG(CAST([Rating] AS DECIMAL)), 1) AS AVG_RATING,
       MAX([Rating]) AS MAX_RATING
FROM [dbo].[ZomatoData1];

-- Add rate categories column
ALTER TABLE [dbo].[ZomatoData1] ADD RATE_CATEGORY VARCHAR(20);

-- Update rate category based on rating
UPDATE [dbo].[ZomatoData1]
SET RATE_CATEGORY = CASE
    WHEN [Rating] >= 1 AND [Rating] < 2.5 THEN 'POOR'
    WHEN [Rating] >= 2.5 AND [Rating] < 3.5 THEN 'GOOD'
    WHEN [Rating] >= 3.5 AND [Rating] < 4.5 THEN 'GREAT'
    WHEN [Rating] >= 4.5 THEN 'EXCELLENT'
    ELSE 'UNKNOWN'
END;
