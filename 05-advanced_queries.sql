Calculate a running total of transaction amounts for each customer, ordered by transaction date and transaction ID.

SELECT
    customer_id,
    transaction_id,
    transaction_date,
    amount,
    SUM(amount) OVER (
        PARTITION BY customer_id
        ORDER BY transaction_date, transaction_id
        ROWS BETWEEN UNBOUNDED PRECEDING
                 AND CURRENT ROW
    ) AS running_total
FROM transactions
ORDER BY customer_id, transaction_date, transaction_id;


Find the difference between each transaction amount and the customers previous transaction amount.

WITH transaction_history AS (
    SELECT
        c.customer_id,
        c.customer_name,
        t.transaction_id,
        t.transaction_date,
        t.amount,
        LAG(t.amount) OVER (
            PARTITION BY t.customer_id
            ORDER BY t.transaction_date, t.transaction_id
        ) AS previous_amount
    FROM customers c
    INNER JOIN transactions t
        ON c.customer_id = t.customer_id
)
SELECT
    customer_id,
    customer_name,
    transaction_id,
    transaction_date,
    amount,
    previous_amount,
    amount - previous_amount AS amount_difference
FROM transaction_history
ORDER BY customer_id, transaction_date, transaction_id;

Rank customers based on their total transaction amounts using DENSE_RANK().

WITH customer_totals AS (
    SELECT
        customer_id,
        SUM(amount) AS total_amount
    FROM transactions
    GROUP BY customer_id
)
SELECT
    customer_id,
    total_amount,
    DENSE_RANK() OVER (
        ORDER BY total_amount DESC
    ) AS rn
FROM customer_totals
ORDER BY rn;
