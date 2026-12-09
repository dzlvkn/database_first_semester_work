WITH generated_pharmacy AS(
	SELECT 
		(ARRAY[
			  'ул. Чистопольская',
			  'ул. Советская',
			  'ул. Ленина',
			  'ул. Пушкина',
			  'ул. Казанская',
			  'ул. Московская',
			  'ул. Садовая',
			  'ул. Лесная',
			  'ул. Центральная',
			  'ул. Мира',
			  'ул. Гагарина',
			  'ул. Школьная',
			  'ул. Парковая',
			  'ул. Набережная',
			  'ул. Полевая',
			  'ул. Зелёная',
			  'ул. Новая',
			  'ул. Октябрьская',
			  'ул. Комсомольская',
			  'ул. Молодёжная'
			])[floor(random() * 20 + 1)::INTEGER] || ', ' || n AS address,
		((ARRAY['00:00', '06:00', '07:00', '08:00', '09:00'])
		[floor(random() * 5 + 1)::INTEGER])::TIME AS opening_time,
		'+7(843)' || floor(random() * 900 + 100)::INTEGER || '-' ||  lpad(floor(random() * 100)::INTEGER::TEXT, 2, '0') || '-' || lpad(n::TEXT, 2, '0') AS phone		
	FROM generate_series(1, 30) AS n
)
INSERT INTO pharmacy(address, opening_time, closing_time, phone)
SELECT
	address, opening_time,
	CASE 
		WHEN opening_time = '00:00' THEN TIME '00:00'
		ELSE opening_time + INTERVAL '13 hours'
	END AS closing_time,
	phone
FROM generated_pharmacy;

INSERT INTO product_type(name)
VALUES
    ('Таблетки'),
    ('Капсулы'),
    ('Мази'),
    ('Кремы'),
    ('Гели'),
    ('Сиропы'),
    ('Капли'),
    ('Спреи'),
    ('Растворы'),
    ('Порошки'),
    ('Суспензии'),
    ('Суппозитории'),
    ('Пластыри'),
    ('Медицинские изделия'),
    ('Средства гигиены');



INSERT INTO supplier(inn, name, address, phone) 
SELECT
	lpad(floor(random() * 100000000)::INTEGER::TEXT, 8, '0') || lpad(n::TEXT, 2, '0') AS inn,
	(ARRAY[
		'ООО «ФармСнаб»',
		'ООО «МедФарм»',
		'ООО «ВитаМед»',
		'ООО «ФармЛогистика»',
		'ООО «Медицинский Альянс»',
		'ООО «ФармРесурс»',
		'ООО «МедСнаб»',
		'ООО «ФармГарант»',
		'ООО «ВитаФарм»',
		'ООО «ФармОпт»',
		'ООО «МедПоставка»',
		'ООО «ФармСервис»',
		'ООО «ФармТрейд»',
		'ООО «МедРесурс»',
		'ООО «Здоровье Плюс»',
		'ООО «ФармПартнёр»',
		'ООО «Медика»',
		'ООО «ФармЭксперт»',
		'ООО «МедЛогистика»',
		'ООО «ФармСтандарт»',
		'ООО «МедТрейд»',
		'ООО «ФармРегион»',
		'ООО «ВитаСнаб»',
		'ООО «МедКомплект»',
		'ООО «ФармПрофи»',
		'ООО «МедГарант»',
		'ООО «ФармИнвест»',
		'ООО «МедАльянс»',
		'ООО «ФармДистрибуция»',
		'ООО «МедОпт»'
	])[n] AS name,
	(ARRAY[
		'г. Москва, ул. Складочная, 12',
		'г. Москва, ул. Дорожная, 8',
		'г. Москва, ул. Промышленная, 15',
		'г. Санкт-Петербург, ул. Софийская, 24',
		'г. Санкт-Петербург, ул. Салова, 36',
		'г. Казань, ул. Техническая, 10',
		'г. Казань, ул. Восстания, 18',
		'г. Казань, ул. Аделя Кутуя, 42',
		'г. Екатеринбург, ул. Монтажников, 7',
		'г. Екатеринбург, ул. Промышленная, 21',
		'г. Новосибирск, ул. Станционная, 14',
		'г. Новосибирск, ул. Большевистская, 32',
		'г. Нижний Новгород, ул. Коминтерна, 16',
		'г. Нижний Новгород, ул. Московское шоссе, 25',
		'г. Самара, ул. Заводское шоссе, 11',
		'г. Самара, ул. Авроры, 28',
		'г. Уфа, ул. Индустриальное шоссе, 19',
		'г. Уфа, ул. Трамвайная, 6',
		'г. Краснодар, ул. Уральская, 45',
		'г. Краснодар, ул. Новороссийская, 17',
		'г. Ростов-на-Дону, ул. Доватора, 23',
		'г. Ростов-на-Дону, ул. Малиновского, 31',
		'г. Пермь, ул. Промышленная, 9',
		'г. Челябинск, ул. Троицкий тракт, 27',
		'г. Воронеж, ул. Димитрова, 38',
		'г. Саратов, ул. Чернышевского, 20',
		'г. Волгоград, ул. Электролесовская, 13',
		'г. Ярославль, ул. Промышленная, 22',
		'г. Тюмень, ул. Республики, 48',
		'г. Ижевск, ул. Воткинское шоссе, 35'
	])[n] AS address,
	'+7(' || floor(random() * 900 + 100)::INTEGER || ')' || floor(random() * 900 + 100)::INTEGER || '-' ||  lpad(floor(random() * 100)::INTEGER::TEXT, 2, '0') || '-' || lpad(n::TEXT, 2, '0') AS phone
FROM generate_series(1, 30) AS n;


WITH generated_employee_gender AS (
    SELECT
		n,
        floor(random() * 2)::INTEGER AS gender
    FROM generate_series(1, 80) AS n
), 
generated_employee_name_role AS (
	SELECT 
		n,
		CASE
		    WHEN gender = 0 THEN
		        (ARRAY[
				    'Анна',
				    'Мария',
				    'Елена',
				    'Наталья',
				    'Екатерина',
				    'Татьяна',
				    'Ирина',
				    'Светлана',
				    'Юлия',
				    'Виктория',
				    'Дарья',
				    'Алина',
				    'Ксения',
				    'София',
				    'Надежда'
				])[floor(random() * 15 + 1)::INTEGER]
		    ELSE
		        (ARRAY[
				    'Александр',
				    'Дмитрий',
				    'Сергей',
				    'Андрей',
				    'Иван',
				    'Михаил',
				    'Артём',
				    'Николай',
				    'Павел',
				    'Роман',
				    'Евгений',
				    'Кирилл',
				    'Антон',
				    'Илья',
				    'Олег'
				])[floor(random() * 15 + 1)::INTEGER]
		END AS first_name,
		CASE
		    WHEN gender = 0 THEN
		        (ARRAY[
				    'Иванова',
				    'Петрова',
				    'Смирнова',
				    'Кузнецова',
				    'Попова',
				    'Соколова',
				    'Лебедева',
				    'Морозова',
				    'Волкова',
				    'Алексеева',
				    'Орлова',
				    'Васильева',
				    'Павлова',
				    'Семёнова',
				    'Фёдорова'
				])[floor(random() * 15 + 1)::INTEGER]
		    ELSE
		        (ARRAY[
				    'Иванов',
				    'Петров',
				    'Смирнов',
				    'Кузнецов',
				    'Попов',
				    'Соколов',
				    'Лебедев',
				    'Козлов',
				    'Макаров',
				    'Захаров',
				    'Соловьёв',
				    'Васильев',
				    'Павлов',
				    'Семёнов',
				    'Фёдоров'
				])[floor(random() * 15 + 1)::INTEGER]
		END AS last_name,
		CASE
		    WHEN n <= 15 THEN 'admin'
		    ELSE 'pharmacist'
		END::role AS role
	FROM generated_employee_gender
)
INSERT INTO employee(pharmacy_id, last_name, first_name, role)
SELECT
	CASE
		WHEN role = 'admin' THEN NULL
		WHEN n <= 45 THEN
			(ARRAY(SELECT pharmacy_id FROM pharmacy ORDER BY pharmacy_id))
			[n - 15]
		ELSE
			(ARRAY(SELECT pharmacy_id FROM pharmacy))
			[floor(random() * (SELECT COUNT(*) FROM pharmacy) + 1)::INTEGER]
	END AS pharmacy_id,
	last_name, first_name, role
FROM generated_employee_name_role;

BEGIN;
COPY product (product_id, manufacturer, name, type_id, dosage, weight_volume, quantity, retail_price) FROM 'C:/Users/ASUS/Desktop/data/product.csv' WITH (FORMAT CSV, HEADER TRUE, ENCODING 'UTF8', NULL 'NULL');
SELECT setval(pg_get_serial_sequence('product', 'product_id'), (SELECT MAX(product_id) FROM product));
COPY batch (batch_id, product_id, batch_number, expiration_date) FROM 'C:/Users/ASUS/Desktop/data/batch.csv' WITH (FORMAT CSV, HEADER TRUE, ENCODING 'UTF8', NULL 'NULL');
SELECT setval(pg_get_serial_sequence('batch', 'batch_id'), (SELECT MAX(batch_id) FROM batch));
COPY orders (order_id, pharmacy_id, supplier_id, employee_id, order_date, status, expected_delivery_date) FROM 'C:/Users/ASUS/Desktop/data/orders.csv' WITH (FORMAT CSV, HEADER TRUE, ENCODING 'UTF8', NULL 'NULL');
SELECT setval(pg_get_serial_sequence('orders', 'order_id'), (SELECT MAX(order_id) FROM orders));
COPY order_item (order_id, product_id, quantity, purchase_price) FROM 'C:/Users/ASUS/Desktop/data/order_item.csv' WITH (FORMAT CSV, HEADER TRUE, ENCODING 'UTF8', NULL 'NULL');
COPY reception (reception_id, order_id, employee_id, date) FROM 'C:/Users/ASUS/Desktop/data/reception.csv' WITH (FORMAT CSV, HEADER TRUE, ENCODING 'UTF8', NULL 'NULL');
SELECT setval(pg_get_serial_sequence('reception', 'reception_id'), (SELECT MAX(reception_id) FROM reception));
COPY reception_item (reception_id, batch_id, quantity) FROM 'C:/Users/ASUS/Desktop/data/reception_item.csv' WITH (FORMAT CSV, HEADER TRUE, ENCODING 'UTF8', NULL 'NULL');
COPY purchase (purchase_id, pharmacy_id, employee_id, datetime) FROM 'C:/Users/ASUS/Desktop/data/purchase.csv' WITH (FORMAT CSV, HEADER TRUE, ENCODING 'UTF8', NULL 'NULL');
SELECT setval(pg_get_serial_sequence('purchase', 'purchase_id'), (SELECT MAX(purchase_id) FROM purchase));
COPY purchase_item (purchase_id, batch_id, quantity, price) FROM 'C:/Users/ASUS/Desktop/data/purchase_item.csv' WITH (FORMAT CSV, HEADER TRUE, ENCODING 'UTF8', NULL 'NULL');
COPY write_off (write_off_id, pharmacy_id, batch_id, employee_id, date, reason, quantity) FROM 'C:/Users/ASUS/Desktop/data/write_off.csv' WITH (FORMAT CSV, HEADER TRUE, ENCODING 'UTF8', NULL 'NULL');
SELECT setval(pg_get_serial_sequence('write_off', 'write_off_id'), (SELECT MAX(write_off_id) FROM write_off));
COPY remainder (pharmacy_id, batch_id, quantity) FROM 'C:/Users/ASUS/Desktop/data/remainder.csv' WITH (FORMAT CSV, HEADER TRUE, ENCODING 'UTF8', NULL 'NULL');
COMMIT;

