Find the total number of transactions made by each customer.

SELECT
    c.customer_id,
    c.customer_name,
    COUNT(t.transaction_id) AS total_transactions
FROM customers c
LEFT JOIN transactions t
    ON c.customer_id = t.customer_id
GROUP BY
    c.customer_id,
    c.customer_name
ORDER BY total_transactions DESC;

Find all transactions where the amount is greater than ₹10,000.

SELECT
    c.customer_name,
    t.transaction_date,
    t.amount
FROM customers c
INNER JOIN transactions t
    ON c.customer_id = t.customer_id
WHERE t.amount > 10000;


Find the total transaction amount for each customer.
Display customers in descending order of total amount.

SELECT
    c.customer_id,
    c.customer_name,
    COALESCE(SUM(t.amount), 0) AS total_amount
FROM customers c
LEFT JOIN transactions t
    ON c.customer_id = t.customer_id
GROUP BY
    c.customer_id,
    c.customer_name
ORDER BY total_amount DESC;


Find customers who have never made a transaction.


SELECT
    c.customer_id,
    c.customer_name
FROM customers c
WHERE NOT EXISTS (
    SELECT 1
    FROM transactions t
    WHERE c.customer_id = t.customer_id
);


Find customers who have made more than two transactions.


SELECT
    c.customer_id,
    c.customer_name
FROM customers c
WHERE c.customer_id IN (
    SELECT
        t.customer_id
    FROM transactions t
    GROUP BY t.customer_id
    HAVING COUNT(t.transaction_id) > 2
);
