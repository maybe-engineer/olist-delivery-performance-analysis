USE olist;

-- Zamówienia: klucz, braki w znacznikach czasu, zakres dat
SELECT COUNT(*) AS wiersze,
    COUNT(DISTINCT order_id) AS unikalne_zamowienia,
    SUM(CASE WHEN order_approved_at IS NULL THEN 1 ELSE 0 END) AS brak_zatwierdzenia,
    SUM(CASE WHEN order_delivered_carrier_date IS NULL THEN 1 ELSE 0 END) AS brak_nadania,
    SUM(CASE WHEN order_delivered_customer_date IS NULL THEN 1 ELSE 0 END) AS brak_dostawy,
    MIN(order_purchase_timestamp) AS pierwszy_zakup,
    MAX(order_purchase_timestamp) AS ostatni_zakup
FROM dbo.orders;

-- Pozycje: klucz złożony, ceny
SELECT COUNT(*) AS wiersze,
    COUNT(DISTINCT CONCAT(order_id, '|', order_item_id)) AS unikalne_pozycje,
    MIN(price) AS min_cena, 
    MAX(price) AS max_cena,
    SUM(CASE WHEN price <= 0 THEN 1 ELSE 0 END) AS ceny_niedodatnie,
    SUM(CASE WHEN freight_value = 0 THEN 1 ELSE 0 END) AS fracht_zero
FROM dbo.order_items;

-- Płatności: typy i wartości
SELECT payment_type, COUNT(*) AS liczba,
    MIN(payment_value) AS min_wartosc, 
    MAX(payment_value) AS max_wartosc
FROM dbo.order_payments
GROUP BY payment_type
ORDER BY liczba DESC;