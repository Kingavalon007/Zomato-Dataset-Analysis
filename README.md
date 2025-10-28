# Zomato Dataset Analysis

This project involves the exploration and analysis of the Zomato dataset using SQL Server. Zomato is a well-known multinational restaurant aggregator and food delivery company based in India. The main goal of this analysis is to gain insights into Zomato's restaurant listings and business operations.

## Dataset Overview

The dataset contains over 9,000 rows with various attributes for each restaurant, including:

- Restaurant ID
- Restaurant Name
- City
- Location
- Cuisines
- Ratings
- Votes
- Average cost for two
- Availability of table booking and online delivery
- And several other fields

## Data Exploration Steps

During the data exploration phase, the following actions were performed:

1. Reviewed table structure, including column names, data types, and constraints.
2. Identified and removed duplicate values in the `RestaurantID` column.
3. Dropped unnecessary columns to streamline the dataset.
4. Merged two tables to add a `Country_Name` column using `CountryCode` as the key.
5. Identified and corrected misspelled city names.
6. Calculated rolling and moving counts of restaurants per city using window functions.
7. Analyzed minimum, maximum, and average values for votes, ratings, and currencies.
8. Created a new categorical column for restaurant ratings.

## Key Insights

From the analysis, several interesting insights emerged:

1. Approximately 90.67% of the dataset entries correspond to restaurants located in India, followed by 4.45% in the USA.
2. Only two countries out of fifteen offer online delivery options widely, specifically about 28.01% of Indian restaurants and 46.67% of restaurants in the UAE provide online delivery.
3. The analysis focused mostly on Indian restaurants given the dataset's composition.
4. Connaught Place in New Delhi has the highest number of listed restaurants (122), followed by Rajouri Garden (99) and Shahdara (87).
5. North Indian cuisine is the most popular in Connaught Place.
6. Out of 122 restaurants in Connaught Place, 54 offer table booking facilities.
7. Restaurants with table booking have slightly higher average ratings (3.9/5) than those without (3.7/5) in Connaught Place.
8. The best moderately priced restaurant (average cost for two < 1000, rating > 4, votes > 4) offering both table booking and online delivery with Indian cuisine is the "India Restaurant" located in Kolkata (RestaurantID - 20747).

