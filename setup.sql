BEGIN;

DROP TABLE IF EXISTS order_items CASCADE;
DROP TABLE IF EXISTS orders CASCADE;
DROP TABLE IF EXISTS products CASCADE;
DROP TABLE IF EXISTS categories CASCADE;
DROP TABLE IF EXISTS customers CASCADE;

CREATE TABLE customers (
    id BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    name VARCHAR(100) NOT NULL
);

CREATE TABLE categories (
    id BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    name VARCHAR(100) NOT NULL UNIQUE
);

CREATE TABLE products (
    id BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    name VARCHAR(100) NOT NULL,
    price NUMERIC(12, 2) NOT NULL CHECK (price >= 0),
    category_id BIGINT NOT NULL REFERENCES categories(id)
);

CREATE TABLE orders (
    id BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    customer_id BIGINT NOT NULL REFERENCES customers(id),
    order_date DATE NOT NULL,
    total_amount NUMERIC(12, 2) CHECK (total_amount >= 0)
);

CREATE TABLE order_items (
    order_id BIGINT NOT NULL REFERENCES orders(id),
    product_id BIGINT NOT NULL REFERENCES products(id),
    quantity INTEGER NOT NULL CHECK (quantity > 0),
    unit_price NUMERIC(12, 2) NOT NULL CHECK (unit_price >= 0),
    PRIMARY KEY (order_id, product_id)
);

CREATE INDEX idx_orders_customer_date
    ON orders(customer_id, order_date);

CREATE INDEX idx_order_items_product
    ON order_items(product_id);

CREATE INDEX idx_products_category
    ON products(category_id);

INSERT INTO customers(name) VALUES
    ('Иванов Иван'),
    ('Петров Петр'),
    ('Сидоров Алексей'),
    ('Кузнецова Анна');

INSERT INTO categories(name) VALUES
    ('Электроника'),
    ('Бытовая техника'),
    ('Книги');

INSERT INTO products(name, price, category_id) VALUES
    ('Ноутбук', 80000, 1),
    ('Телефон', 50000, 1),
    ('Наушники', 5000, 1),
    ('Холодильник', 60000, 2),
    ('Микроволновка', 12000, 2),
    ('SQL для начинающих', 1500, 3),
    ('Ненужный товар', 100, 3);

INSERT INTO orders(customer_id, order_date, total_amount) VALUES
    (1, CURRENT_DATE - 1, 85000),
    (1, CURRENT_DATE - 40, 1500),
    (2, CURRENT_DATE - 400, 62000),
    (3, date_trunc('year', CURRENT_DATE) - INTERVAL '1 year' + INTERVAL '3 months', 5000);

INSERT INTO order_items(order_id, product_id, quantity, unit_price) VALUES
    (1, 1, 1, 80000),
    (1, 3, 1, 5000),
    (2, 6, 1, 1500),
    (3, 4, 1, 60000),
    (3, 5, 1, 12000),
    (4, 3, 1, 5000);

COMMIT;
