# Cardholder-Geographic-and-Demographic-Fraud-Pattern

# Cardholder, Geographic, and Demographic Fraud Patterns with SQL

## Summary
Looked at who gets hit by fraud and how it unfolds on a single card, using 1.85M
simulated card transactions: repeat victims, timing between frauds, distance from
home, age, gender, and state.

 Tools: DuckDB, SQL.

## Data

Sparkov simulated credit card transactions, from Kaggle:
[Simulated Credit Card Transactions](https://www.kaggle.com/kartik2112/fraud-detection)

The CSV files are not included because of their size. A free Kaggle
account is needed to download them.

## Folder Structure

```
card-fraud-sql-analysis/
    ├── README.md
    ├── fraudTrain.csv
    └── fraudTest.csv
    ├── f3_queries.sql
```
## How to Run

1. Download and unzip the data from the Kaggle link above.
2. Put `fraudTrain.csv` and `fraudTest.csv` in the same folder as
   `f3_queries.sql`.
3. Install [DuckDB](https://duckdb.org/install/).
4. Open a terminal in that folder, type `duckdb`, then run:
   `.read f3_queries.sql`

The queries use DuckDB's `read_csv_auto` function. Other databases, such
as PostgreSQL, need a different command to load the CSV files.

## Key Findings
1. **Fraud comes in bursts:** among repeat frauds on the same card, 48% came within
   1 hour of the previous fraud and 99.7% within 24 hours. This supports a rule
   that freezes or steps up checks on a card right after a confirmed fraud.
2. **Distance is not a signal here:** fraud rate was 0.46% to 0.53% in every
   distance band between cardholder and merchant, from under 10 miles to 75+.
3. **Age:** ages 55 to 64 had the highest fraud rates (0.73% for women, 0.67% for
   men). Women aged 35 to 44 had the lowest (0.32%).
4. **States:** Oregon (0.75%) and Virginia (0.65%) had the highest rates among states
   with 20,000+ transactions.
5. **Most cards were hit:** 97.7% of cards had at least one fraud and 40% had 11 or
   more. That is far higher than real life, which shows the data is simulated.

## Limitations
The data is simulated, so real fraud is far rarer and spread across fewer cards.
Distance and demographics showed little or no signal, and I report that as is.
Card numbers are masked to the last 4 digits.



## Files
- `f3_queries.sql`: all queries


