
Calculate the total transaction amount for each month.

SELECT
    EXTRACT(YEAR FROM transaction_date) AS transaction_year,
    EXTRACT(MONTH FROM transaction_date) AS transaction_month,
    SUM(amount) AS total_amount
FROM transactions
GROUP BY
    EXTRACT(YEAR FROM transaction_date),
    EXTRACT(MONTH FROM transaction_date)
ORDER BY
    transaction_year,
    transaction_month;
		
	
Find transactions where the amount is greater than the average transaction amount across all customers.

SELECT
    c.customer_id,
    c.customer_name,
    t.transaction_id,
    t.amount
FROM customers c
INNER JOIN transactions t
    ON c.customer_id = t.customer_id
WHERE t.amount > (
    SELECT AVG(e.amount)
    FROM transactions e
    WHERE e.customer_id = t.customer_id
)
ORDER BY c.customer_id, t.transaction_id;

Find the top three customers based on their total transaction amount.

SELECT
    c.customer_id,
    c.customer_name,
    SUM(t.amount) AS total_amount
FROM customers c
INNER JOIN transactions t
    ON c.customer_id = t.customer_id
GROUP BY
    c.customer_id,
    c.customer_name
ORDER BY total_amount DESC
LIMIT 3;


Find each customers highest transaction amount, including the transaction date.

WITH ranked_transactions AS (
    SELECT
        c.customer_id,
        c.customer_name,
        t.transaction_id,
        t.transaction_date,
        t.amount,
        ROW_NUMBER() OVER (
            PARTITION BY c.customer_id
            ORDER BY t.amount DESC, t.transaction_id
        ) AS rn
    FROM customers c
    INNER JOIN transactions t
        ON c.customer_id = t.customer_id
)
SELECT
    customer_id,
    customer_name,
    transaction_date,
    amount AS highest_amount
FROM ranked_transactions
WHERE rn = 1
ORDER BY customer_id;


Find the second-highest distinct transaction amount for each customer.

SELECT transaction_id
FROM transactions
QUALIFY DENSE_RANK() OVER (
    PARTITION BY customer_id
    ORDER BY amount DESC
) = 2;
