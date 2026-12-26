-- Fraud Project 3: Cardholder, Geographic, and Demographic Fraud Patterns
-- Data: Sparkov simulated card transactions (Kaggle), train + test files combined
-- Tool: DuckDB. Put fraudTrain.csv and fraudTest.csv next to this file.

-- Setup: combine both files (Jan 2019 - Dec 2020)
CREATE OR REPLACE TABLE transactions AS
SELECT * FROM read_csv_auto('fraudTrain.csv')
UNION ALL
SELECT * FROM read_csv_auto('fraudTest.csv');

-- 1. How many cards were hit by fraud, and how many times each?
WITH per_card AS (
    SELECT cc_num, SUM(is_fraud) AS frauds
    FROM transactions
    GROUP BY cc_num
)
SELECT CASE WHEN frauds = 0  THEN '0'
            WHEN frauds <= 5  THEN '1-5'
            WHEN frauds <= 10 THEN '6-10'
            ELSE                   '11+' END AS frauds_per_card,
       COUNT(*)                               AS cards,
       ROUND(100.0 * COUNT(*) / SUM(COUNT(*)) OVER (), 1) AS pct_of_cards
FROM per_card
GROUP BY frauds_per_card
ORDER BY MIN(frauds);

-- 2. Top 10 most-targeted cards (card number masked to the last 4 digits)
SELECT RIGHT(CAST(cc_num AS VARCHAR), 4)                         AS card_last4,
       SUM(is_fraud)                                             AS frauds,
       ROUND(SUM(CASE WHEN is_fraud = 1 THEN amt END), 0)        AS fraud_dollars
FROM transactions
GROUP BY cc_num
ORDER BY frauds DESC
LIMIT 10;

-- 3. Fraud bursts: time between consecutive frauds on the same card
WITH f AS (
    SELECT cc_num, trans_date_trans_time AS ts
    FROM transactions
    WHERE is_fraud = 1
),
g AS (
    SELECT cc_num,
           ts - LAG(ts) OVER (PARTITION BY cc_num ORDER BY ts) AS gap
    FROM f
)
SELECT CASE WHEN gap < INTERVAL 1 HOUR  THEN '1: under 1 hour'
            WHEN gap < INTERVAL 1 DAY   THEN '2: 1-24 hours'
            WHEN gap < INTERVAL 7 DAY   THEN '3: 1-7 days'
            ELSE                             '4: 7+ days' END   AS gap_since_prior_fraud,
       COUNT(*)                                                  AS frauds
FROM g
WHERE gap IS NOT NULL
GROUP BY gap_since_prior_fraud
ORDER BY gap_since_prior_fraud;

-- 4. Does the distance between cardholder and merchant matter? (haversine, miles)
WITH d AS (
    SELECT is_fraud,
           2 * 3959 * ASIN(SQRT(
               POWER(SIN(RADIANS(merch_lat - lat) / 2), 2)
               + COS(RADIANS(lat)) * COS(RADIANS(merch_lat))
                 * POWER(SIN(RADIANS(merch_long - long) / 2), 2))) AS miles
    FROM transactions
)
SELECT CASE WHEN miles < 10  THEN '1: under 10 mi'
            WHEN miles < 25  THEN '2: 10-24 mi'
            WHEN miles < 50  THEN '3: 25-49 mi'
            WHEN miles < 75  THEN '4: 50-74 mi'
            ELSE                  '5: 75+ mi' END           AS distance_band,
       COUNT(*)                                             AS txns,
       SUM(is_fraud)                                        AS frauds,
       ROUND(100.0 * SUM(is_fraud) / COUNT(*), 2)           AS fraud_rate_pct
FROM d
GROUP BY distance_band
ORDER BY distance_band;

-- 5. Fraud rate by cardholder age band and gender
WITH c AS (
    SELECT *, DATE_DIFF('year', dob, CAST(trans_date_trans_time AS DATE)) AS age
    FROM transactions
)
SELECT CASE WHEN age < 25 THEN '1: under 25'
            WHEN age < 35 THEN '2: 25-34'
            WHEN age < 45 THEN '3: 35-44'
            WHEN age < 55 THEN '4: 45-54'
            WHEN age < 65 THEN '5: 55-64'
            ELSE               '6: 65+' END                 AS age_band,
       gender,
       COUNT(*)                                             AS txns,
       ROUND(100.0 * SUM(is_fraud) / COUNT(*), 2)           AS fraud_rate_pct
FROM c
GROUP BY age_band, gender
ORDER BY age_band, gender;

-- 6. Top 10 states by fraud rate (states with 20,000+ transactions)
SELECT state,
       COUNT(*)                                             AS txns,
       SUM(is_fraud)                                        AS frauds,
       ROUND(100.0 * SUM(is_fraud) / COUNT(*), 2)           AS fraud_rate_pct
FROM transactions
GROUP BY state
HAVING COUNT(*) >= 20000
ORDER BY fraud_rate_pct DESC
LIMIT 10;
