USE olist;
GO

CREATE OR ALTER VIEW dbo.v_items_per_order AS
SELECT order_id,
    COUNT(*) AS n_pozycji,
    COUNT(DISTINCT seller_id) AS n_sprzedawcow,
    SUM(price) AS wartosc_towarow,
    SUM(freight_value) AS fracht,
    MAX(shipping_limit_date) AS limit_nadania
FROM dbo.order_items
GROUP BY order_id;

GO

CREATE OR ALTER VIEW dbo.v_payments_per_order AS
SELECT order_id,
    COUNT(*) AS n_platnosci,
    COUNT(DISTINCT payment_type) AS n_metod,
    SUM(payment_value) AS wartosc_platnosci,
    MAX(payment_installments) AS max_raty
FROM dbo.order_payments
GROUP BY order_id;
GO