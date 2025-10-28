CREATE TABLE zomatodata1 (
    restaurantid BIGINT PRIMARY KEY,
    restaurantname TEXT,
    countrycode INT,
    city TEXT,
    address TEXT,
    locality TEXT,
    localityverbose TEXT,
    cuisines TEXT,
    currency TEXT,
    has_table_booking TEXT, -- 'Yes' / 'No' strings for now
    has_online_delivery TEXT, -- 'Yes' / 'No'
    is_delivering_now TEXT, -- 'Yes' / 'No'
    switch_to_order_menu TEXT, -- can be dropped later as per cleaning script
    price_range INT,
    votes TEXT, -- initially TEXT because some rows may be empty/invalid, converted later
    average_cost_for_two TEXT, -- will be converted to NUMERIC later
    rating TEXT -- will be converted to NUMERIC (3,2) later
);

CREATE TABLE zomato_country(
    countrycode INT PRIMARY KEY,
    country VARCHAR(100)
);

INSERT INTO zomato_country (countrycode, country) VALUES
    (1, 'India'),
    (14, 'Australia'),
    (30, 'Brazil'),
    (37, 'Canada'),
    (94, 'Indonesia'),
    (148, 'New Zealand'),
    (162, 'Philippines'),
    (166, 'Qatar'),
    (184, 'Singapore'),
    (189, 'South Africa'),
    (191, 'Sri Lanka'),
    (208, 'Turkey'),
    (214, 'United Arab Emirates'),
    (215, 'United Kingdom'),
    (216, 'United States');
