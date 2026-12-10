-- Wszystkie tabele i kolumny wraz z ich typem
SELECT
    TABLE_NAME,
    COLUMN_NAME,
    DATA_TYPE,
    CHARACTER_MAXIMUM_LENGTH,
    NUMERIC_PRECISION,
    NUMERIC_SCALE,
    IS_NULLABLE
FROM INFORMATION_SCHEMA.COLUMNS
WHERE TABLE_SCHEMA = 'dbo'
AND TABLE_NAME IN ('orders', 'order_items', 'order_payments', 'order_reviews', 'customers', 'sellers', 'products', 'geolocation', 'category_translation')
ORDER BY TABLE_NAME, ORDINAL_POSITION;

-- Ilość wierszy z nadmiarową ilością unikalnych kluczy
SELECT 'orders' AS tabela, COUNT(*) - COUNT(DISTINCT order_id) AS nadmiar
FROM dbo.orders
UNION ALL SELECT 'customers', COUNT(*) - COUNT(DISTINCT customer_id) 
FROM dbo.customers
UNION ALL SELECT 'products', COUNT(*) - COUNT(DISTINCT product_id) 
FROM dbo.products
UNION ALL SELECT 'sellers', COUNT(*) - COUNT(DISTINCT seller_id) 
FROM dbo.sellers
UNION ALL SELECT 'category_translation', COUNT(*) - COUNT(DISTINCT product_category_name) 
FROM dbo.category_translation
UNION ALL SELECT 'order_items', COUNT(*) - COUNT(DISTINCT CONCAT(order_id, '|', order_item_id)) 
FROM dbo.order_items
UNION ALL SELECT 'order_payments', COUNT(*) - COUNT(DISTINCT CONCAT(order_id, '|', payment_sequential)) 
FROM dbo.order_payments;

-- Stosunek wierszy do unikalnych recenzji i unikalnych par (review id i order id). Taka sama liczba wierszy i unkalnych par potwierdza że para jest kluczem złożonym
SELECT 
    COUNT(*) AS wiersze, 
    COUNT(DISTINCT review_id)  AS unikalne_review_id,
    COUNT(DISTINCT CONCAT(review_id, '|', order_id)) AS unikalne_pary
FROM dbo.order_reviews;

-- Dodanie nowych kluczy
IF OBJECT_ID('dbo.pk_orders', 'PK') IS NULL -- Sprawdzenie przed wykonaniem - jeżeli klucz głowny nie istnieje, dodaj go
    ALTER TABLE dbo.orders ADD CONSTRAINT pk_orders
    PRIMARY KEY (order_id);
IF OBJECT_ID('dbo.pk_customers', 'PK') IS NULL
    ALTER TABLE dbo.customers ADD CONSTRAINT pk_customers
    PRIMARY KEY (customer_id);
IF OBJECT_ID('dbo.pk_products', 'PK') IS NULL
    ALTER TABLE dbo.products ADD CONSTRAINT pk_products
    PRIMARY KEY (product_id);
IF OBJECT_ID('dbo.pk_sellers', 'PK') IS NULL
    ALTER TABLE dbo.sellers ADD CONSTRAINT pk_sellers
    PRIMARY KEY (seller_id);
IF OBJECT_ID('dbo.pk_category_translation', 'PK') IS NULL
    ALTER TABLE dbo.category_translation ADD CONSTRAINT pk_category_translation
    PRIMARY KEY (product_category_name);
IF OBJECT_ID('dbo.pk_order_items', 'PK') IS NULL
    ALTER TABLE dbo.order_items ADD CONSTRAINT pk_order_items
    PRIMARY KEY (order_id, order_item_id);
IF OBJECT_ID('dbo.pk_order_payments', 'PK') IS NULL
    ALTER TABLE dbo.order_payments ADD CONSTRAINT pk_order_payments
    PRIMARY KEY (order_id, payment_sequential);
IF OBJECT_ID('dbo.pk_order_reviews', 'PK') IS NULL
    ALTER TABLE dbo.order_reviews ADD CONSTRAINT pk_order_reviews
    PRIMARY KEY (review_id, order_id);

-- Ilość wierszy w relacji w których jeden z kluczy nie ma pary w drugiej tabeli
SELECT 'orders -> customers' AS relacja, COUNT(*) AS osierocone
FROM dbo.orders AS o
LEFT JOIN dbo.customers AS c ON c.customer_id = o.customer_id
WHERE c.customer_id IS NULL
UNION ALL
SELECT 'order_items -> orders', COUNT(*)
FROM dbo.order_items AS i
LEFT JOIN dbo.orders AS o ON o.order_id = i.order_id
WHERE o.order_id IS NULL
UNION ALL
SELECT 'order_items -> products', COUNT(*)
FROM dbo.order_items AS i
LEFT JOIN dbo.products AS p ON p.product_id = i.product_id
WHERE p.product_id IS NULL
UNION ALL
SELECT 'order_items -> sellers', COUNT(*)
FROM dbo.order_items AS i
LEFT JOIN dbo.sellers AS s ON s.seller_id = i.seller_id
WHERE s.seller_id IS NULL
UNION ALL
SELECT 'order_payments -> orders', COUNT(*)
FROM dbo.order_payments AS p
LEFT JOIN dbo.orders AS o ON o.order_id = p.order_id
WHERE o.order_id IS NULL
UNION ALL
SELECT 'order_reviews -> orders', COUNT(*)
FROM dbo.order_reviews AS r
LEFT JOIN dbo.orders AS o ON o.order_id = r.order_id
WHERE o.order_id IS NULL
UNION ALL
SELECT 'products -> category_translation', COUNT(*)
FROM dbo.products AS p
LEFT JOIN dbo.category_translation AS t ON t.product_category_name =
p.product_category_name
WHERE p.product_category_name IS NOT NULL
AND t.product_category_name IS NULL;

-- Dodawnie kluczy obcych w relacjach gdzie ilość "osierocone" = 0
IF OBJECT_ID('dbo.fk_orders_customers', 'F') IS NULL -- Sprawdzenie przed wykonaniem - jeżeli klucz obcy nie istnieje, dodaj go
    ALTER TABLE dbo.orders
        ADD CONSTRAINT fk_orders_customers FOREIGN KEY (customer_id) REFERENCES dbo.customers (customer_id);
IF OBJECT_ID('dbo.fk_items_orders', 'F') IS NULL
    ALTER TABLE dbo.order_items
        ADD CONSTRAINT fk_items_orders FOREIGN KEY (order_id) REFERENCES dbo.orders (order_id);
IF OBJECT_ID('dbo.fk_items_products', 'F') IS NULL
    ALTER TABLE dbo.order_items
        ADD CONSTRAINT fk_items_products FOREIGN KEY (product_id) REFERENCES dbo.products (product_id);
IF OBJECT_ID('dbo.fk_items_sellers', 'F') IS NULL
    ALTER TABLE dbo.order_items
        ADD CONSTRAINT fk_items_sellers FOREIGN KEY (seller_id) REFERENCES dbo.sellers (seller_id);
IF OBJECT_ID('dbo.fk_payments_orders', 'F') IS NULL
    ALTER TABLE dbo.order_payments
        ADD CONSTRAINT fk_payments_orders FOREIGN KEY (order_id) REFERENCES dbo.orders (order_id);
IF OBJECT_ID('dbo.fk_reviews_orders', 'F') IS NULL
    ALTER TABLE dbo.order_reviews
        ADD CONSTRAINT fk_reviews_orders FOREIGN KEY (order_id) REFERENCES dbo.orders (order_id);