# Banking Transaction Analytics | SQL Portfolio Project

A practical SQL portfolio project exploring customer transaction activity, spending patterns, and analytical reporting using a **fictional banking dataset**.

**Repository:** [Banking-Transaction-Analytics](https://github.com/homalaa/Banking-Transaction-Analytics)

## Project Overview

This project demonstrates how SQL can answer common banking analytics questions. It uses two related tables to analyze transaction frequency, customer spending, inactive customers, monthly trends, and transaction rankings.

The dataset is synthetic and intended for learning and portfolio demonstration. Results are analytical examples, not findings about real banking customers.

## Business Objectives

- Measure transaction counts and total spending by customer.
- Identify customers without transactions.
- Find high-value and above-average transactions.
- Analyze monthly transaction totals and trends.
- Rank customers and transactions using window functions.
- Compare transactions with previous customer activity.

## Dataset

| Table | Rows | Description |
|---|---:|---|
| `customers` | 10 | Customer ID, name, and city |
| `transactions` | 25 | Transaction ID, customer ID, date, and amount |

**Relationship:** `customers.customer_id = transactions.customer_id` (one customer to many transactions). Customer `110` intentionally has no matching transaction, making it useful for testing outer joins and anti-joins.

### Schema

```sql
CREATE TABLE customers (
    customer_id INT,
    customer_name VARCHAR(100),
    city VARCHAR(50)
);

CREATE TABLE transactions (
    transaction_id INT,
    customer_id INT,
    transaction_date DATE,
    amount DECIMAL(10,2)
);
```

These are the original learning-project table definitions; primary-key and foreign-key constraints are not enforced in this version.

## SQL Techniques Demonstrated

- `INNER JOIN` and `LEFT JOIN`
- `GROUP BY`, `HAVING`, `COUNT`, `SUM`, and `AVG`
- Correlated and non-correlated subqueries, `IN`, `NOT EXISTS`
- Common table expressions (CTEs)
- `ROW_NUMBER()`, `DENSE_RANK()`, and `LAG()`
- Running totals with explicit window frames
- Date-based grouping and sorting
- Snowflake-style `QUALIFY`

## Business Questions

| # | Analysis | Main technique |
|---|---|---|
| 1 | Transaction count per customer, including zero | `LEFT JOIN`, `COUNT` |
| 2 | Transactions above 10,000 | `INNER JOIN`, `WHERE` |
| 3 | Total amount per customer | `SUM`, `GROUP BY` |
| 4 | Customers with no transactions | `NOT EXISTS` |
| 5 | Customers with more than two transactions | `IN`, `HAVING` |
| 6 | Monthly transaction totals | `EXTRACT`, `GROUP BY` |
| 7 | Transactions above the overall average | Scalar subquery |
| 8 | Top three customers by total amount | `SUM`, `ORDER BY`, `LIMIT` |
| 9 | Highest transaction and its date per customer | `ROW_NUMBER` |
| 10 | Second-highest distinct amount per customer | `DENSE_RANK`, `QUALIFY` |
| 11 | Running total per customer | `SUM() OVER` |
| 12 | Change from previous transaction | `LAG` |
| 13 | Customer ranking by total amount | CTE, `DENSE_RANK` |

**Note:** Analysis #7 uses the average across *all* transactions. A correlated average per customer answers a different question.

## Example Queries

### Customers with no transactions

```sql
SELECT c.customer_id, c.customer_name
FROM customers c
WHERE NOT EXISTS (
    SELECT 1
    FROM transactions t
    WHERE t.customer_id = c.customer_id
);
```

### Top three customers by total transaction amount

```sql
SELECT c.customer_id, c.customer_name,
       SUM(t.amount) AS total_amount
FROM customers c
JOIN transactions t
  ON c.customer_id = t.customer_id
GROUP BY c.customer_id, c.customer_name
ORDER BY total_amount DESC, c.customer_id
LIMIT 3;
```

### Running transaction total

```sql
SELECT customer_id, transaction_id, transaction_date, amount,
       SUM(amount) OVER (
           PARTITION BY customer_id
           ORDER BY transaction_date, transaction_id
           ROWS BETWEEN UNBOUNDED PRECEDING AND CURRENT ROW
       ) AS running_total
FROM transactions
ORDER BY customer_id, transaction_date, transaction_id;
```

## Example Findings From the Sample Data

- **10 customers** and **25 transactions** are represented.
- Customer **110 (Anjali Rao)** has no transactions.
- Customer **105 (Karthik Raj)** has the highest total transaction amount: **55,000**.
- The sample transactions span **January through March 2026**.

These observations apply only to the supplied fictional dataset.

## Recommended Repository Structure

```text
Banking-Transaction-Analytics/
├── README.md
├── sql/
│   ├── 01_create_tables.sql
│   ├── 02_insert_data.sql
│   ├── 03_basic_queries.sql
│   ├── 04_intermediate_queries.sql
│   └── 05_advanced_queries.sql
└── documentation/
    ├── business_requirements.md
    └── query_results.md
```

*This is a suggested organization; adjust the paths to match the files actually uploaded.*

## How to Run

1. Open a SQL environment that supports the query syntax (the examples use Snowflake-compatible SQL, including `QUALIFY`).
2. Run the table-creation script.
3. Run the sample-data INSERT script once.
4. Run individual analytical queries.
5. Compare outputs with the documented sample findings.

**Tip:** If running the scripts again, avoid inserting the same sample rows twice. The starter schema does not enforce uniqueness.

## Future Enhancements

- Add primary-key and foreign-key constraints where supported.
- Add duplicate, NULL, orphan-record, and invalid-amount validation queries.
- Document expected query results and edge cases.
- Expand the dataset to include multiple years and tied transaction amounts.
- Add a star-schema reporting model and incremental-loading example.
- Include query-performance comparisons with reproducible measurements.

## Author

**Homalaa R S**  
[GitHub profile](https://github.com/homalaa)
