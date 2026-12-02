USE olist;

SELECT 'zamowienia' AS dane, z.n AS zrodlo, w.n AS po_przeksztalceniu, 
CASE WHEN z.n = w.n THEN 'OK' ELSE 'ROZNICA' END AS status_zamowienia
FROM (SELECT COUNT(*) AS n FROM dbo.orders) z
CROSS JOIN (SELECT COUNT(*) AS n 
FROM dbo.v_orders_xl) w

UNION ALL

SELECT 'pozycje', z.n, w.n, CASE WHEN z.n = w.n THEN 'OK' ELSE 'ROZNICA' END
FROM (SELECT COUNT(*) AS n FROM dbo.order_items) z
CROSS JOIN (SELECT COUNT(*) AS n 
FROM dbo.v_items_xl) w

UNION ALL

SELECT 'platnosci (zam.)', z.n, w.n, CASE WHEN z.n = w.n THEN 'OK' ELSE 'ROZNICA' END
FROM (SELECT COUNT(DISTINCT order_id) AS n 
FROM dbo.order_payments) z
CROSS JOIN (SELECT COUNT(*) AS n 
FROM dbo.v_payments_xl) w;

-- duplikaty klucza w widokach (oczekiwane 0)
SELECT 'v_orders_xl' AS widok, COUNT(*) - COUNT(DISTINCT order_id) AS duplikaty 
FROM dbo.v_orders_xl

UNION ALL

SELECT 'v_payments_xl', COUNT(*) - COUNT(DISTINCT order_id) 
FROM dbo.v_payments_xl

UNION ALL

SELECT 'v_items_xl', COUNT(*) - COUNT(DISTINCT CONCAT(order_id, '|', order_item_id)) 
FROM dbo.v_items_xl;