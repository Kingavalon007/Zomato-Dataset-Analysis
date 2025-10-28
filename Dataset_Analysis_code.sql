/* =====================================================
   BASE VIEW FOR ALL ANALYSIS: india_data
   ===================================================== */
CREATE OR REPLACE VIEW india_data AS
SELECT d.*, c.country
FROM zomatodata1 d
JOIN zomato_country c 
  ON d.countrycode = c.countrycode
WHERE c.country = 'India';

/* =====================================================
   1. Rolling/Moving Count of Restaurants in Indian Cities
   ===================================================== */
WITH city_counts AS (
    SELECT city, locality, COUNT(*) AS total_rest
    FROM india_data
    GROUP BY city, locality
),
city_totals AS (
    SELECT city, SUM(total_rest) AS city_total
    FROM city_counts
    GROUP BY city
)
SELECT cc.city, cc.locality, cc.total_rest, ct.city_total,
       ROUND(cc.total_rest::numeric / ct.city_total * 100, 2) AS pct_share,
       RANK() OVER (PARTITION BY cc.city ORDER BY cc.total_rest DESC) AS locality_rank,
       SUM(cc.total_rest) OVER (PARTITION BY cc.city ORDER BY cc.total_rest DESC) AS rolling_sum
FROM city_counts cc
JOIN city_totals ct USING (city)
ORDER BY cc.city, locality_rank;

/* =====================================================
   2. View: TOTAL_COUNT
   ===================================================== */
CREATE OR REPLACE VIEW total_count AS
SELECT c.country, COUNT(*) AS rest_count,
       COUNT(*) OVER() AS total_rest
FROM zomatodata1 d
JOIN zomato_country c ON d.countrycode = c.countrycode
GROUP BY c.country;

SELECT * FROM total_count;

/* =====================================================
   3. Percentage of Restaurants in Each Country
   ===================================================== */
WITH ct1 AS (
    SELECT c.country, COUNT(*) AS rest_count
    FROM zomatodata1 d
    JOIN zomato_country c ON d.countrycode = c.countrycode
    GROUP BY c.country
),
grand_total AS (
    SELECT COUNT(*) AS total_rest FROM zomatodata1
)
SELECT a.country, a.rest_count,
       ROUND((a.rest_count::numeric / g.total_rest) * 100, 2) AS percentage
FROM ct1 a, grand_total g
ORDER BY percentage DESC;

/* =====================================================
   4. View: COUNTRY_REST
   ===================================================== */
CREATE OR REPLACE VIEW country_rest AS
SELECT c.country, COUNT(*) AS rest_count
FROM zomatodata1 d
JOIN zomato_country c ON d.countrycode = c.countrycode
GROUP BY c.country;

SELECT * FROM country_rest;

/* =====================================================
   5. Countries Providing Online Delivery
   ===================================================== */
SELECT c.country,
       COUNT(*) AS total_rest,
       ROUND((COUNT(*)::numeric / cr.rest_count) * 100, 2) AS percentage_online_delivery
FROM zomatodata1 d
JOIN zomato_country c ON d.countrycode = c.countrycode
JOIN country_rest cr USING (country)
WHERE d.has_online_delivery ILIKE 'yes'
GROUP BY c.country, cr.rest_count
ORDER BY total_rest DESC;

/* =====================================================
   6. City & Locality in India with MAX Restaurants
   ===================================================== */
WITH ct AS (
    SELECT city, locality, COUNT(*) AS rest_count
    FROM india_data
    GROUP BY city, locality
)
SELECT locality, rest_count
FROM ct
WHERE rest_count = (SELECT MAX(rest_count) FROM ct);

/* =====================================================
   7. Types of Food in Locality with MAX Restaurants
   ===================================================== */
WITH max_loc AS (
    SELECT locality
    FROM (
        SELECT locality, COUNT(*) AS rest_count
        FROM india_data
        GROUP BY locality
    ) t
    WHERE rest_count = (SELECT MAX(rest_count) FROM (
        SELECT COUNT(*) AS rest_count FROM india_data GROUP BY locality
    ) m)
)
SELECT DISTINCT b.locality, b.cuisines
FROM max_loc a
JOIN india_data b USING (locality);

/* =====================================================
   8. View: VF – Split Cuisines
   ===================================================== */
CREATE OR REPLACE VIEW vf AS
SELECT country, city, locality,
       regexp_split_to_table(cuisines, E'\\|') AS cuisines
FROM india_data;

SELECT * FROM vf;

/* =====================================================
   9. Most Popular Food in Locality with MAX Restaurants
   ===================================================== */
WITH max_loc AS (
    SELECT locality
    FROM (
        SELECT locality, COUNT(*) AS rest_count
        FROM india_data
        GROUP BY locality
    ) t
    WHERE rest_count = (SELECT MAX(rest_count) FROM (
        SELECT COUNT(*) AS rest_count FROM india_data GROUP BY locality
    ) m)
)
SELECT vf.cuisines, COUNT(*) AS cuisine_count
FROM vf
JOIN max_loc b USING (locality)
GROUP BY vf.cuisines
ORDER BY cuisine_count DESC;

/* =====================================================
   10. Localities in India with MIN Restaurants
   ===================================================== */
WITH ct AS (
    SELECT city, locality, COUNT(*) AS rest_count
    FROM india_data
    GROUP BY city, locality
)
SELECT * 
FROM ct
WHERE rest_count = (SELECT MIN(rest_count) FROM ct)
ORDER BY city;

/* =====================================================
   11. Table Booking Option in Locality with MAX Restaurants
   ===================================================== */
WITH max_loc AS (
    SELECT locality
    FROM (
        SELECT locality, COUNT(*) AS rest_count
        FROM india_data
        GROUP BY locality
    ) t
    WHERE rest_count = (SELECT MAX(rest_count) FROM (
        SELECT COUNT(*) AS rest_count FROM india_data GROUP BY locality
    ) m)
)
SELECT a.locality, COUNT(*) AS table_booking_option
FROM india_data a
JOIN max_loc b USING (locality)
WHERE a.has_table_booking ILIKE 'yes'
GROUP BY a.locality;

/* =====================================================
   12. Rating Effect with & Without Table Booking
   ===================================================== */
WITH categories AS (
    SELECT unnest(ARRAY['WITH_TABLE','WITHOUT_TABLE']) AS table_booking_opt
),
stats AS (
    SELECT CASE WHEN LOWER(has_table_booking) = 'yes' THEN 'WITH_TABLE'
                ELSE 'WITHOUT_TABLE' END AS table_booking_opt,
           COUNT(*) AS total_rest,
           ROUND(AVG(rating), 2) AS avg_rating
    FROM india_data
    WHERE locality = 'Connaught Place'
      AND rating IS NOT NULL
    GROUP BY 1
)
SELECT cat.table_booking_opt,
       COALESCE(s.total_rest,0) AS total_rest,
       s.avg_rating
FROM categories cat
LEFT JOIN stats s USING (table_booking_opt);

/* =====================================================
   13. Avg Rating by Location
   ===================================================== */
SELECT country, city, locality,
       COUNT(*) AS total_rest,
       ROUND(AVG(rating), 2) AS avg_rating
FROM india_data
WHERE rating IS NOT NULL
GROUP BY country, city, locality
ORDER BY total_rest DESC;

/* =====================================================
   14. Best Restaurants in India (Filters)
   ===================================================== */
SELECT *
FROM india_data
WHERE LOWER(has_table_booking) = 'yes'
  AND LOWER(has_online_delivery) = 'yes'
  AND price_range <= 3
  AND votes > 1000
  AND average_cost_for_two < 1000
  AND rating > 4
  AND cuisines ILIKE '%indian%';

/* =====================================================
   15. Restaurants with Table Booking & High Rating by Price Range
   ===================================================== */
SELECT price_range, COUNT(*) AS no_of_rest
FROM india_data
WHERE rating >= 4.5
  AND has_table_booking ILIKE 'yes'
GROUP BY price_range;

/* =====================================================
   16. Trend of Avg Ratings by Price Range
   ===================================================== */
SELECT price_range, COUNT(*) AS total_restaurants,
       ROUND(AVG(rating), 2) AS avg_rating
FROM india_data
WHERE rating IS NOT NULL
GROUP BY price_range
ORDER BY price_range;

/* =====================================================
   17. Distribution of Votes: Table Booking vs No Booking
   ===================================================== */
SELECT CASE WHEN LOWER(has_table_booking) = 'yes' THEN 'Table Booking'
            ELSE 'No Table Booking' END AS booking_status,
       CASE
            WHEN votes BETWEEN 0 AND 100 THEN '0-100'
            WHEN votes BETWEEN 101 AND 500 THEN '101-500'
            WHEN votes BETWEEN 501 AND 1000 THEN '501-1000'
            WHEN votes > 1000 THEN '>1000'
            ELSE 'Unknown'
       END AS votes_bucket,
       COUNT(*) AS restaurant_count
FROM india_data
GROUP BY booking_status, votes_bucket
ORDER BY booking_status, votes_bucket;

/* =====================================================
   18. Top Cities by Avg Votes Per Restaurant
   ===================================================== */
SELECT city, COUNT(*) AS total_restaurants,
       ROUND(AVG(votes), 2) AS avg_votes
FROM india_data
GROUP BY city
ORDER BY avg_votes DESC
LIMIT 10;

/* =====================================================
   19. Correlation Between Cost for Two and Avg Rating by City
   ===================================================== */
SELECT city,
       ROUND(AVG(average_cost_for_two), 2) AS avg_cost_for_two,
       ROUND(AVG(rating), 2) AS avg_rating,
       COUNT(*) AS total_restaurants
FROM india_data
GROUP BY city
ORDER BY avg_cost_for_two DESC;

/* =====================================================
   20. Restaurants Offering Both Online Delivery & Table Booking
   ===================================================== */
WITH city_total AS (
    SELECT city, COUNT(*) AS total_rest
    FROM india_data
    GROUP BY city
)
SELECT d.city, COUNT(*) AS restaurants_with_both,
       ROUND((COUNT(*)::numeric / ct.total_rest) * 100, 2) AS pct_with_both
FROM india_data d
JOIN city_total ct USING (city)
WHERE has_online_delivery ILIKE 'yes'
  AND has_table_booking ILIKE 'yes'
GROUP BY d.city, ct.total_rest
ORDER BY restaurants_with_both DESC;

/* =====================================================
   21. Most Popular Cuisines by City
   ===================================================== */
WITH cuisine_split AS (
    SELECT city, TRIM(cuisine) AS cuisine
    FROM india_data
    CROSS JOIN LATERAL regexp_split_to_table(cuisines, E'\\|') AS cuisine
)
SELECT city, cuisine, COUNT(*) AS rest_count
FROM cuisine_split
GROUP BY city, cuisine
ORDER BY city, rest_count DESC;

/* =====================================================
   22. Top Rated Cuisines
   ===================================================== */
WITH cuisine_split AS (
    SELECT TRIM(cuisine) AS cuisine, rating
    FROM india_data
    CROSS JOIN LATERAL regexp_split_to_table(cuisines, E'\\|') AS cuisine
    WHERE rating IS NOT NULL
)
SELECT cuisine, COUNT(*) AS total_restaurants,
       ROUND(AVG(rating), 2) AS avg_rating
FROM cuisine_split
GROUP BY cuisine
HAVING COUNT(*) >= 5
ORDER BY avg_rating DESC;

/* =====================================================
   23. Correlation: Votes vs Ratings
   ===================================================== */
SELECT ROUND(AVG(votes), 2) AS avg_votes,
       ROUND(AVG(rating), 2) AS avg_rating,
       COUNT(*) AS total_restaurants
FROM india_data
WHERE rating IS NOT NULL;

/* =====================================================
   24. Highest Avg Cost for Two by City
   ===================================================== */
SELECT city,
       ROUND(AVG(average_cost_for_two), 2) AS avg_cost_for_two,
       COUNT(*) AS total_restaurants
FROM india_data
GROUP BY city
ORDER BY avg_cost_for_two DESC
LIMIT 10;

/* =====================================================
   25. Best Value Cities (High Rating, Low Cost)
   ===================================================== */
SELECT city, ROUND(AVG(rating), 2) AS avg_rating,
       ROUND(AVG(average_cost_for_two), 2) AS avg_cost_for_two,
       COUNT(*) AS total_restaurants
FROM india_data
WHERE rating >= 4.0
  AND average_cost_for_two <= 800
GROUP BY city
ORDER BY avg_rating DESC, avg_cost_for_two ASC;
