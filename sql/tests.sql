SET search_path TO public;
-- trg_check_employee_role
-- корректная операция
BEGIN;
INSERT INTO orders (
    pharmacy_id, supplier_id, employee_id,
    order_date, expected_delivery_date)
VALUES (1, 1, 1, '2026-12-01', '2026-12-15');
SELECT * FROM orders ORDER BY order_id DESC LIMIT 1;
ROLLBACK;

-- некорректная операция
BEGIN;
INSERT INTO orders (
    pharmacy_id, supplier_id, employee_id,
    order_date, expected_delivery_date)
VALUES (1, 1, 20, '2026-12-01', '2026-12-15');
ROLLBACK;

-- trg_check_emp_pharm_date
-- корректная операция
BEGIN;
INSERT INTO reception (order_id, employee_id)
VALUES (137, 40);
SELECT * FROM reception ORDER BY reception_id DESC LIMIT 1;
ROLLBACK;

-- некорреткные операция
BEGIN;
INSERT INTO reception (order_id, employee_id)
VALUES (137, 1);
ROLLBACK;

BEGIN;
INSERT INTO reception (order_id, employee_id)
VALUES (137, 20);
ROLLBACK;

BEGIN;
INSERT INTO reception (order_id, employee_id, date)
VALUES (137, 40, '2021-11-11');
ROLLBACK;

-- trg_check_is_recep_full & trg_increase_remainder
-- корректная операция
BEGIN;

INSERT INTO reception (order_id, employee_id)
VALUES (137, 40)
RETURNING reception_id;

INSERT INTO reception_item (
    reception_id, batch_id, quantity)
VALUES
    (129, 340, 14),
    (129, 413, 27),
    (129, 40, 42);
	
SET CONSTRAINTS trg_check_is_recep_full IMMEDIATE;
SELECT * FROM reception_item WHERE reception_id = 129;

ROLLBACK;

-- некорреткная операция
BEGIN;

INSERT INTO reception (order_id, employee_id)
VALUES (137, 40)
RETURNING reception_id;

INSERT INTO reception_item (
    reception_id, batch_id, quantity)
VALUES
    (130, 340, 14),
    (130, 413, 27),
    (130, 40, 24);
	
SET CONSTRAINTS trg_check_is_recep_full IMMEDIATE;

ROLLBACK;


-- trg_check_pharmacist
-- корректная операция
BEGIN;
INSERT INTO purchase (pharmacy_id, employee_id)
VALUES (5, 20);
SELECT * FROM purchase
ORDER BY purchase_id DESC LIMIT 1;
ROLLBACK;

-- некорректный запрос
BEGIN;
INSERT INTO purchase (pharmacy_id, employee_id)
VALUES (5, 1);
ROLLBACK;

-- trg_check_inf_before_selling & trg_change_remainder
-- корректная операция
-- 1
BEGIN;

INSERT INTO purchase (pharmacy_id, employee_id)
VALUES (19, 34)
RETURNING purchase_id;

SELECT * FROM remainder
WHERE pharmacy_id = 19 AND batch_id = 419;

INSERT INTO purchase_item (
    purchase_id, batch_id, quantity, price)
VALUES (207, 419, 2, 590.0);

SELECT * FROM remainder
WHERE pharmacy_id = 19 AND batch_id = 419;

ROLLBACK;

-- 2
BEGIN;

INSERT INTO purchase (pharmacy_id, employee_id)
VALUES (19, 34)
RETURNING purchase_id;

SELECT * FROM remainder
WHERE pharmacy_id = 19 AND batch_id = 419;

INSERT INTO purchase_item (
    purchase_id, batch_id, quantity, price)
VALUES (208, 419, 14, 590.0);

SELECT * FROM remainder
WHERE pharmacy_id = 19 AND batch_id = 419;

ROLLBACK;

-- некорректная операция
-- 1
BEGIN;

INSERT INTO purchase (pharmacy_id, employee_id)
VALUES (19, 34)
RETURNING purchase_id;

INSERT INTO purchase_item (
    purchase_id, batch_id, quantity, price)
VALUES (209, 419, 20, 590.0);

ROLLBACK;

-- 2
BEGIN;

UPDATE batch
SET expiration_date = CURRENT_DATE - 1
WHERE batch_id = 419;

INSERT INTO purchase (pharmacy_id, employee_id)
VALUES (19, 34)
RETURNING purchase_id;

INSERT INTO purchase_item (
    purchase_id, batch_id, quantity, price)
VALUES (210, 419, 1, 590.0);

ROLLBACK;

-- trg_write_off & trg_decrease_remainder_after_write_off
-- корректная операция
-- 1
BEGIN;

SELECT * FROM remainder
WHERE pharmacy_id = 19 AND batch_id = 419;

INSERT INTO write_off (
    pharmacy_id, batch_id, employee_id, reason, quantity)
VALUES (19, 419, 34, 'damaged', 2);

SELECT * FROM remainder
WHERE pharmacy_id = 19 AND batch_id = 419;

ROLLBACK;
-- 2
BEGIN;

SELECT * FROM remainder
WHERE pharmacy_id = 19 AND batch_id = 419;

INSERT INTO write_off (
    pharmacy_id, batch_id, employee_id, reason, quantity)
VALUES (19, 419, 34, 'damaged', 14);

SELECT * FROM remainder
WHERE pharmacy_id = 19 AND batch_id = 419;

ROLLBACK;

-- некорректная операция
-- 1
BEGIN;

INSERT INTO write_off (
    pharmacy_id, batch_id, employee_id, reason, quantity)
VALUES (19, 419, 34, 'damaged', 30);

ROLLBACK;
-- 2
BEGIN;

INSERT INTO write_off (
    pharmacy_id, batch_id, employee_id, reason, quantity)
VALUES (19, 419, 34, 'expired', 1);

ROLLBACK;

-- trg_write_to_price_journal
-- корректная операция
BEGIN;

SELECT product_id, retail_price
FROM product
WHERE product_id = 1;

UPDATE product
SET retail_price = retail_price + 100
WHERE product_id = 1;

SELECT * FROM audit.price_history
WHERE product_id = 1;

ROLLBACK;
-- некорректная операция
BEGIN;

UPDATE product
SET retail_price = -100
WHERE product_id = 1;

ROLLBACK;