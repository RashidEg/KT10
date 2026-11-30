-- 1. Клиенты с заказами в текущем месяце
SELECT
    c.id,
    c.name,
    SUM(o.total_amount) AS total_order_amount
FROM customers AS c
JOIN orders AS o
    ON o.customer_id = c.id
WHERE o.order_date >= date_trunc('month', CURRENT_DATE)
  AND o.order_date < date_trunc('month', CURRENT_DATE) + INTERVAL '1 month'
GROUP BY c.id, c.name
ORDER BY total_order_amount DESC;


-- 2. Продукты дороже средней цены своей категории
WITH average_prices AS (
    SELECT
        category_id,
        AVG(price) AS average_price
    FROM products
    GROUP BY category_id
)
SELECT
    p.id,
    p.name,
    p.price,
    cat.name AS category_name,
    ap.average_price
FROM products AS p
JOIN categories AS cat
    ON cat.id = p.category_id
JOIN average_prices AS ap
    ON ap.category_id = p.category_id
WHERE p.price > ap.average_price
ORDER BY p.price ASC;


-- 3. Заказы с товарами категории "Электроника"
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
      AND cat.name = 'Электроника'
)
ORDER BY o.order_date ASC;


-- 4. Клиенты без заказов в прошлом году
SELECT
    c.id,
    c.name
FROM customers AS c
WHERE NOT EXISTS (
    SELECT 1
    FROM orders AS o
    WHERE o.customer_id = c.id
      AND o.order_date >= date_trunc('year', CURRENT_DATE) - INTERVAL '1 year'
      AND o.order_date < date_trunc('year', CURRENT_DATE)
)
ORDER BY c.name ASC;


-- 5. Продукты, которые ни разу не заказывались
SELECT
    p.id,
    p.name,
    p.price
FROM products AS p
WHERE NOT EXISTS (
    SELECT 1
    FROM order_items AS oi
    WHERE oi.product_id = p.id
)
ORDER BY p.name ASC;
