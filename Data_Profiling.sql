-------------------------------------------------------------------------------
-- 1. DATA PROFILING & CLEANING 
-------------------------------------------------------------------------------

-- View all columns and data types
SELECT column_name, data_type
FROM information_schema.columns
WHERE table_name = 'zomatodata1';

-- List all tables in the current database
SELECT DISTINCT table_catalog, table_name
FROM information_schema.columns;

-- Preview all rows
SELECT * FROM zomatodata1;

-- Check for duplicate RestaurantIDs (show only duplicates)
SELECT restaurantid, COUNT(*) AS cnt
FROM zomatodata1
GROUP BY restaurantid
HAVING COUNT(*) > 1
ORDER BY cnt DESC;

-- Preview country reference table
SELECT * FROM zomato_country;

-- Remove a specific row by RestaurantID (if needed)
DELETE FROM zomatodata1
WHERE restaurantid = 18306543;

-- Preview after cleaning
SELECT * FROM zomatodata1;

-------------------------------------------------------------------------------
-- 2. FIX CITY NAMES
-------------------------------------------------------------------------------

-- Preview possibly misspelled cities
SELECT DISTINCT city
FROM zomatodata1
WHERE city LIKE '%?%';

-- Fix: Replace '?' with 'i' in City names
UPDATE zomatodata1
SET city = REPLACE(city, '?', 'i')
WHERE city LIKE '%?%';

-- City summary report
SELECT countrycode, city, COUNT(*) AS total_rest
FROM zomatodata1
GROUP BY countrycode, city
ORDER BY countrycode, city, total_rest DESC;

-------------------------------------------------------------------------------
-- 3. LOCALITY ROLLING COUNT (for Indian cities - countrycode=1)
-------------------------------------------------------------------------------

WITH localitycount AS (
    SELECT city, locality, COUNT(*) AS count_locality
    FROM zomatodata1
    WHERE countrycode = 1   -- India's country code
    GROUP BY city, locality
)
SELECT city, locality, count_locality,
    SUM(count_locality) OVER (PARTITION BY city ORDER BY locality) AS roll_count
FROM localitycount
ORDER BY city, count_locality DESC;

-------------------------------------------------------------------------------
-- 4. DROP UNUSED COLUMNS
-------------------------------------------------------------------------------

ALTER TABLE zomatodata1 DROP COLUMN IF EXISTS address;
ALTER TABLE zomatodata1 DROP COLUMN IF EXISTS localityverbose;
ALTER TABLE zomatodata1 DROP COLUMN IF EXISTS switch_to_order_menu;

-------------------------------------------------------------------------------
-- 5. DATA QUALITY CHECKS
-------------------------------------------------------------------------------

-- Null/Blank Cuisines
SELECT cuisines, COUNT(*) AS cnt
FROM zomatodata1
WHERE cuisines IS NULL OR BTRIM(cuisines) = ''
GROUP BY cuisines
ORDER BY cnt DESC;

-- All cuisines frequency
SELECT cuisines, COUNT(*) AS cnt
FROM zomatodata1
GROUP BY cuisines
ORDER BY cnt DESC;

-- Currency summary
SELECT currency, COUNT(*) AS cnt
FROM zomatodata1
GROUP BY currency
ORDER BY cnt DESC;

-- YES/NO columns
SELECT DISTINCT has_table_booking FROM zomatodata1;
SELECT DISTINCT has_online_delivery FROM zomatodata1;
SELECT DISTINCT is_delivering_now FROM zomatodata1;

-- Price range frequency
SELECT DISTINCT price_range FROM zomatodata1;

-------------------------------------------------------------------------------
-- 6. COLUMN TYPE CLEANUP
-------------------------------------------------------------------------------

-- Ensure Votes is INT
ALTER TABLE zomatodata1 ALTER COLUMN votes TYPE INT USING votes::integer;

-- Ensure Average_Cost_for_two is NUMERIC(10,2)
ALTER TABLE zomatodata1 ALTER COLUMN average_cost_for_two TYPE NUMERIC(10,2) USING average_cost_for_two::numeric;

-- Ensure Rating is NUMERIC(3,2)
ALTER TABLE zomatodata1 ALTER COLUMN rating TYPE NUMERIC(3,2) USING rating::numeric;
-- Checking the DataType of column 

SELECT column_name, data_type
FROM information_schema.columns
WHERE table_schema = 'public'      -- change if your schema is different
  AND table_name   = 'zomatodata1'
  AND column_name  IN ('rating', 'average_cost_for_two', 'votes');

-------------------------------------------------------------------------------
-- 7. STATISTICS & BASIC ANALYSIS
-------------------------------------------------------------------------------

-- Votes stats
SELECT MIN(votes) AS min_vt,
       AVG(votes) AS avg_vt,
       MAX(votes) AS max_vt
FROM zomatodata1;

-- Cost stats by currency
SELECT currency,
       MIN(average_cost_for_two) AS min_cst,
       AVG(average_cost_for_two) AS avg_cst,
       MAX(average_cost_for_two) AS max_cst
FROM zomatodata1
GROUP BY currency;

-- Rating stats
SELECT MIN(rating) AS min_rating,
       ROUND(AVG(rating),1) AS avg_rating,
       MAX(rating) AS max_rating
FROM zomatodata1;

-- All restaurants where Rating >= 4
SELECT rating FROM zomatodata1 WHERE rating >= 4;

-------------------------------------------------------------------------------
-- 8. INDEXING SUGGESTIONS
-------------------------------------------------------------------------------

CREATE INDEX IF NOT EXISTS ix_zomato_country_city_locality 
    ON zomatodata1 (countrycode, city, locality);

CREATE INDEX IF NOT EXISTS ix_zomato_table_online
    ON zomatodata1 (has_table_booking, has_online_delivery);

-------------------------------------------------------------------------------
-- DONE!
-------------------------------------------------------------------------------
