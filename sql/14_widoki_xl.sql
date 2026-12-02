USE olist;
GO

CREATE OR ALTER VIEW dbo.v_orders_xl AS
SELECT
    o.order_id,
    c.customer_unique_id,
    c.customer_state AS stan_klienta,
    o.order_status,
    o.order_purchase_timestamp,
    o.order_approved_at,
    o.order_delivered_carrier_date,
    o.order_delivered_customer_date,
    o.order_estimated_delivery_date,
    DATEFROMPARTS(YEAR(o.order_purchase_timestamp), MONTH(o.order_purchase_timestamp), 1) AS miesiac_zakupu,
    CAST(DATEDIFF(second, o.order_purchase_timestamp, o.order_approved_at) / 86400.0 AS decimal(9,3)) AS dni_zatwierdzenia,
    CAST(DATEDIFF(second, o.order_approved_at, o.order_delivered_carrier_date) / 86400.0 AS decimal(9,3)) AS dni_przekazania,
    CAST(DATEDIFF(second, o.order_delivered_carrier_date, o.order_delivered_customer_date) / 86400.0 AS decimal(9,3)) AS dni_transportu,
    CAST(DATEDIFF(second, o.order_purchase_timestamp, o.order_delivered_customer_date) / 86400.0 AS decimal(9,3)) AS dni_calkowite,
    CASE WHEN o.order_status = 'delivered'
        AND o.order_delivered_customer_date IS NOT NULL
        THEN CASE WHEN o.order_delivered_customer_date > o.order_estimated_delivery_date THEN 1 ELSE 0 END END AS czy_spozniona
FROM dbo.orders o
LEFT JOIN dbo.customers c ON c.customer_id = o.customer_id;

GO

CREATE OR ALTER VIEW dbo.v_items_xl AS
SELECT i.order_id, i.order_item_id, i.product_id, i.seller_id, s.seller_state AS stan_sprzedawcy,
COALESCE(t.product_category_name_english, p.product_category_name, 'unknown') AS kategoria, i.shipping_limit_date, i.price, i.freight_value
FROM dbo.order_items i
LEFT JOIN dbo.products p ON p.product_id = i.product_id
LEFT JOIN dbo.category_translation t ON t.product_category_name = p.product_category_name
LEFT JOIN dbo.sellers s ON s.seller_id = i.seller_id;

GO

CREATE OR ALTER VIEW dbo.v_payments_xl AS
SELECT * FROM dbo.v_payments_per_order;

GO