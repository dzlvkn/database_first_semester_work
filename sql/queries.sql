-- 1
SELECT name, dosage, weight_volume, quantity, retail_price
FROM product
WHERE retail_price > 500
ORDER BY retail_price DESC
LIMIT 10;

-- 2
SELECT p.address, sup.name, CONCAT_WS(' ', emp.last_name, emp.first_name) AS admin, o.order_date, o.status
FROM orders o 
JOIN pharmacy p ON o.pharmacy_id = p.pharmacy_id
JOIN supplier sup ON o.supplier_id = sup.supplier_id
JOIN employee emp ON o.employee_id = emp.employee_id;

-- 3
SELECT p.address, prod.name, b.batch_number, re.quantity, b.expiration_date
FROM remainder re 
JOIN pharmacy p ON re.pharmacy_id = p.pharmacy_id
JOIN batch b ON b.batch_id = re.batch_id
JOIN product prod ON b.product_id = prod.product_id;

-- 4
SELECT sup.inn, sup.name, sup.address, sup.phone
FROM supplier sup 
LEFT JOIN orders o ON o.supplier_id = sup.supplier_id
WHERE o.order_id IS NULL;

-- 5
SELECT ph.address, SUM(pi.price*pi.quantity) AS revenue
FROM pharmacy ph
JOIN purchase pu ON pu.pharmacy_id = ph.pharmacy_id
JOIN purchase_item pi ON pi.purchase_id = pu.purchase_id
WHERE EXTRACT(YEAR FROM pu.datetime) = 2025
GROUP BY ph.address
HAVING SUM(pi.price*pi.quantity) > 5000
ORDER BY revenue DESC;

-- 6
SELECT p.name, SUM(pi.quantity) AS quantity
FROM purchase_item pi 
JOIN batch b ON pi.batch_id = b.batch_id
JOIN product p ON p.product_id = b.product_id
GROUP BY p.product_id
HAVING SUM(pi.quantity) > 10
ORDER BY quantity DESC
LIMIT 10;

-- 7
SELECT name, retail_price
FROM product
WHERE retail_price > (SELECT AVG(retail_price)  FROM product) 
ORDER BY retail_price DESC;

-- 8
SELECT ph.address
FROM pharmacy ph 
WHERE EXISTS
		(SELECT r.pharmacy_id
		FROM remainder r JOIN batch b ON r.batch_id = b.batch_id
		WHERE r.pharmacy_id = ph.pharmacy_id AND b.expiration_date BETWEEN CURRENT_DATE AND (CURRENT_DATE + 30));

-- 9
WITH tab1 AS (
    SELECT o.pharmacy_id,
           SUM(oi.quantity * oi.purchase_price) AS ordered_cost
    FROM order_item oi
    JOIN orders o ON oi.order_id = o.order_id
    WHERE o.status = 'delivered'
    GROUP BY o.pharmacy_id
),
tab2 AS (
    SELECT pu.pharmacy_id,
           SUM(pi.quantity * pi.price) AS revenue
    FROM purchase pu
    JOIN purchase_item pi ON pu.purchase_id = pi.purchase_id
    GROUP BY pu.pharmacy_id
)
SELECT ph.address,
       COALESCE(tab1.ordered_cost, 0) AS ordered_cost,
       COALESCE(tab2.revenue, 0) AS revenue
FROM pharmacy ph
LEFT JOIN tab1 ON ph.pharmacy_id = tab1.pharmacy_id
LEFT JOIN tab2 ON ph.pharmacy_id = tab2.pharmacy_id
ORDER BY revenue DESC;

-- 10
SELECT py.name AS type_name, prod.name AS product_name, SUM(pi.price * pi.quantity) AS revenue, 
	DENSE_RANK() OVER (PARTITION BY py.name ORDER BY SUM(pi.price * pi.quantity) DESC) AS rank
FROM product prod 
JOIN product_type py ON py.type_id = prod.type_id
JOIN batch b ON prod.product_id = b.product_id
JOIN purchase_item pi ON b.batch_id = pi.batch_id
GROUP BY prod.product_id, prod.name, py.name
ORDER BY py.name, rank;

-- 11
SELECT p.product_id, p.name
FROM reception_item ri
JOIN batch b ON ri.batch_id = b.batch_id
JOIN product p ON p.product_id = b.product_id
EXCEPT
SELECT p.product_id, p.name
FROM purchase_item pi 
JOIN batch b ON pi.batch_id = b.batch_id
JOIN product p ON p.product_id = b.product_id;

-- 12
SELECT o.order_id, ph.address, CONCAT_WS(' ', emp.last_name, emp.first_name) AS employee, 
	sup.name AS supplier, o.order_date, o.expected_delivery_date, r.date,
	(r.date - o.order_date) AS delivery_days, 
	CASE
		WHEN (o.expected_delivery_date = r.date) THEN 'Вовремя'
		WHEN (o.expected_delivery_date > r.date) THEN 'Досрочно'
		WHEN (o.expected_delivery_date < r.date) THEN 'С опозданием'
	END AS delivery_result
FROM reception r 
JOIN orders o ON o.order_id = r.order_id
JOIN pharmacy ph ON ph.pharmacy_id = o.pharmacy_id
JOIN employee emp ON emp.employee_id = r.employee_id
JOIN supplier sup ON o.supplier_id = sup.supplier_id;

-- 13
CREATE OR REPLACE VIEW v_remainder AS 
SELECT ph.address, prod.name, b.batch_number, r.quantity, r.quantity * prod.retail_price AS sum,  b.expiration_date
FROM remainder r
JOIN pharmacy ph ON r.pharmacy_id = ph.pharmacy_id
JOIN batch b ON r.batch_id = b.batch_id
JOIN product prod ON b.product_id = prod.product_id;

SELECT * FROM v_remainder;

-- 14
SELECT DATE_TRUNC('MONTH', pr.datetime) AS month, SUM(pi.quantity * pi.price) AS revenue
FROM purchase pr
JOIN purchase_item pi ON pi.purchase_id = pr.purchase_id
GROUP BY DATE_TRUNC('MONTH', pr.datetime)
ORDER BY month;

-- 15
SELECT wo.reason, SUM(wo.quantity) AS total_quantity, 
	SUM(wo.quantity * prod.retail_price) AS total_retail_value
FROM write_off wo
JOIN batch b ON wo.batch_id = b.batch_id
JOIN product prod ON prod.product_id = b.product_id
GROUP BY wo.reason;