-- PostgreSQL-параметризация через PREPARE.
-- В pgAdmin сначала выполните PREPARE и затем EXECUTE.

-- 1. Клиенты с заказами за заданный период
PREPARE customers_for_period(date, date) AS
SELECT
    c.id,
    c.name,
    SUM(o.total_amount) AS total_order_amount
FROM customers AS c
JOIN orders AS o
    ON o.customer_id = c.id
WHERE o.order_date >= $1
  AND o.order_date < $2
GROUP BY c.id, c.name
ORDER BY total_order_amount DESC;

EXECUTE customers_for_period(
    date_trunc('month', CURRENT_DATE)::date,
    (date_trunc('month', CURRENT_DATE) + INTERVAL '1 month')::date
);


-- 2. Заказы с товарами заданной категории
PREPARE orders_by_category(text) AS
SELECT DISTINCT
    o.id,
    o.order_date,
    c.name AS customer_name,
    o.total_amount
FROM orders AS o
JOIN customers AS c
    ON c.id = o.customer_id
WHERE EXISTS (
    SELECT 1
    FROM order_items AS oi
    JOIN products AS p
        ON p.id = oi.product_id
    JOIN categories AS cat
        ON cat.id = p.category_id
    WHERE oi.order_id = o.id
      AND cat.name = $1
)
ORDER BY o.order_date ASC;

EXECUTE orders_by_category('Электроника');


-- 3. Клиенты без заказов за заданный год
PREPARE customers_without_orders(date, date) AS
SELECT
    c.id,
    c.name
FROM customers AS c
WHERE NOT EXISTS (
    SELECT 1
    FROM orders AS o
    WHERE o.customer_id = c.id
      AND o.order_date >= $1
      AND o.order_date < $2
)
ORDER BY c.name ASC;

EXECUTE customers_without_orders(
    (date_trunc('year', CURRENT_DATE) - INTERVAL '1 year')::date,
    date_trunc('year', CURRENT_DATE)::date
);


-- Освобождение подготовленных запросов
DEALLOCATE PREPARE customers_for_period;
DEALLOCATE PREPARE orders_by_category;
DEALLOCATE PREPARE customers_without_orders;
