-- 1
CREATE OR REPLACE FUNCTION calculate_order_cost(f_order_id BIGINT)
RETURNS NUMERIC
LANGUAGE sql
AS $$
	SELECT SUM(purchase_price * quantity)
	FROM order_item
	WHERE order_id = f_order_id
$$;

-- 2
CREATE OR REPLACE FUNCTION get_pharmacy_revenue(p_pharmacy_id BIGINT)
RETURNS TABLE(address VARCHAR, period DATE, revenue NUMERIC)
LANGUAGE sql
AS $$
	SELECT ph.address, DATE_TRUNC('year', pu.datetime)::DATE AS period, COALESCE(SUM(pi.quantity * pi.price), 0)
	FROM pharmacy ph
	LEFT JOIN purchase pu ON ph.pharmacy_id = pu.pharmacy_id
	LEFT JOIN purchase_item pi ON pi.purchase_id = pu.purchase_id
	WHERE ph.pharmacy_id = p_pharmacy_id
	GROUP BY ph.address, DATE_TRUNC('year', pu.datetime)::DATE
	ORDER BY period;
$$;

-- 3
CREATE OR REPLACE FUNCTION write_off_product(p_pharmacy_id BIGINT, p_batch_id BIGINT, p_employee_id BIGINT, p_quantity INTEGER, p_reason VARCHAR)
RETURNS boolean
LANGUAGE plpgsql
AS $$ 
	DECLARE
		cur_quantity INTEGER;
	BEGIN 
	    IF (p_reason NOT IN ('expired', 'damaged') OR p_reason IS NULL) THEN RAISE EXCEPTION 'Причина списания недопустимая';
	    END IF;
	
	    IF (p_quantity <= 0 OR p_quantity IS NULL) THEN RAISE EXCEPTION 'Количество списываемого товара должно быть положительным';
	    END IF;
	
	    IF NOT EXISTS (
	        SELECT 1
	        FROM employee
	        WHERE employee_id = p_employee_id AND pharmacy_id = p_pharmacy_id AND role = 'pharmacist'
	    ) THEN RAISE EXCEPTION 'Сотрудник не имеет права списывать товары в данной аптеке';
	    END IF;
	
	    SELECT quantity
	    INTO cur_quantity
	    FROM remainder
	    WHERE pharmacy_id = p_pharmacy_id AND batch_id = p_batch_id
		FOR UPDATE;
	
	    IF (cur_quantity IS NULL) THEN RAISE EXCEPTION 'Остатков товара данной партии не найдено';
	    END IF;
	
	    IF (cur_quantity < p_quantity) THEN RAISE EXCEPTION 'Количество списываемого товара превышает количество имеющегося';
	    END IF;
	
	    IF p_reason = 'expired' AND NOT EXISTS (
	        SELECT 1
	        FROM batch
	        WHERE batch_id = p_batch_id AND expiration_date < CURRENT_DATE
	    ) THEN RAISE EXCEPTION 'Срок годности товара не истёк или не установлен';
	    END IF;
	
	    INSERT INTO write_off (pharmacy_id, batch_id, employee_id, date, reason, quantity)
	    VALUES (p_pharmacy_id, p_batch_id, p_employee_id, CURRENT_DATE, p_reason::reason, p_quantity);
	RETURN TRUE;
	END;
$$;