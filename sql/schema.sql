CREATE TABLE pharmacy (
	pharmacy_id BIGINT GENERATED ALWAYS AS IDENTITY, 
	address VARCHAR(255) NOT NULL,
	opening_time TIME NOT NULL,
	closing_time TIME NOT NULL,
	phone VARCHAR(20),
	CONSTRAINT pk_pharmacy PRIMARY KEY(pharmacy_id),
	CONSTRAINT uq_address UNIQUE (address),
	CONSTRAINT uq_phone UNIQUE (phone),
	CONSTRAINT ck_pharmacy_phone CHECK (phone SIMILAR TO '\+7\([1-9][0-9]{2}\)[0-9]{3}(-[0-9]{2}){2}')
);

CREATE TYPE role AS ENUM('admin', 'pharmacist');

CREATE TABLE employee(
	employee_id BIGINT GENERATED ALWAYS AS IDENTITY,
	pharmacy_id BIGINT,
	last_name VARCHAR(100) NOT NULL,
	first_name VARCHAR(100) NOT NULL,
	role role NOT NULL,
	CONSTRAINT pk_employee PRIMARY KEY(employee_id),
	CONSTRAINT ck_pharmacy CHECK ((role = 'pharmacist' AND pharmacy_id IS NOT NULL) OR (role = 'admin' AND pharmacy_id IS NULL)),
	FOREIGN KEY (pharmacy_id) REFERENCES pharmacy(pharmacy_id) ON DELETE RESTRICT
);

CREATE TABLE product_type(
	type_id BIGINT GENERATED ALWAYS AS IDENTITY,
	name VARCHAR(100) NOT NULL,
	CONSTRAINT pk_type PRIMARY KEY(type_id),
	CONSTRAINT uq_type UNIQUE (name)
);

CREATE TABLE product(
	product_id BIGINT GENERATED ALWAYS AS IDENTITY,
	manufacturer VARCHAR(100) NOT NULL,
	name VARCHAR(255) NOT NULL,
	type_id BIGINT NOT NULL,
	dosage VARCHAR(50),
	weight_volume VARCHAR(50),
	quantity INTEGER,
	retail_price NUMERIC(10,2) NOT NULL,
	CONSTRAINT pk_product PRIMARY KEY(product_id),
	CONSTRAINT uq_product UNIQUE NULLS NOT DISTINCT (manufacturer, name, type_id, dosage, weight_volume, quantity),
	CONSTRAINT ck_product_quantity CHECK (quantity > 0),
	CONSTRAINT ck_product_retail_price CHECK (retail_price > 0),
	FOREIGN KEY (type_id) REFERENCES product_type(type_id) ON DELETE RESTRICT
);


CREATE TABLE batch(
	batch_id BIGINT GENERATED ALWAYS AS IDENTITY,
	product_id BIGINT NOT NULL,
	batch_number VARCHAR(100) NOT NULL,
	expiration_date DATE,
	CONSTRAINT pk_batch PRIMARY KEY(batch_id),
	CONSTRAINT uq_batch UNIQUE (product_id, batch_number),
	FOREIGN KEY (product_id) REFERENCES product(product_id) ON DELETE RESTRICT
);

CREATE TABLE remainder(
	pharmacy_id BIGINT,
	batch_id BIGINT,
	quantity INTEGER NOT NULL,
	CONSTRAINT pk_remainder PRIMARY KEY(pharmacy_id, batch_id),
	CONSTRAINT ck_remainder_quantity CHECK (quantity > 0),
	FOREIGN KEY (pharmacy_id) REFERENCES pharmacy(pharmacy_id) ON DELETE RESTRICT,
	FOREIGN KEY (batch_id) REFERENCES batch(batch_id) ON DELETE RESTRICT
);

CREATE TABLE supplier(
	supplier_id BIGINT GENERATED ALWAYS AS IDENTITY,
	inn VARCHAR(10) NOT NULL,
	name VARCHAR(100) NOT NULL,
	address VARCHAR(255) NOT NULL,
	phone VARCHAR(20),
	CONSTRAINT pk_supplier PRIMARY KEY(supplier_id),
	CONSTRAINT uq_inn UNIQUE (inn),
	CONSTRAINT uq_supplier_phone UNIQUE (phone),
	CONSTRAINT ck_inn CHECK (inn SIMILAR TO '[0-9]{10}'),
	CONSTRAINT ck_supplier_phone CHECK (phone SIMILAR TO '\+7\([1-9][0-9]{2}\)[0-9]{3}(-[0-9]{2}){2}')
);

CREATE TYPE status AS ENUM('created', 'shipped', 'delivered', 'cancelled');

CREATE TABLE orders(
	order_id BIGINT GENERATED ALWAYS AS IDENTITY,
	pharmacy_id BIGINT NOT NULL,
	supplier_id BIGINT NOT NULL,
	employee_id BIGINT NOT NULL,
	order_date DATE NOT NULL,
	status status NOT NULL DEFAULT 'created',
	expected_delivery_date DATE NOT NULL,
	CONSTRAINT pk_order PRIMARY KEY(order_id),
	CONSTRAINT ck_order_date CHECK (order_date <= CURRENT_DATE),
	CONSTRAINT ck_expected_delivery_date CHECK (expected_delivery_date  >= order_date),
	FOREIGN KEY (pharmacy_id) REFERENCES pharmacy(pharmacy_id) ON DELETE RESTRICT,
	FOREIGN KEY (supplier_id) REFERENCES supplier(supplier_id) ON DELETE RESTRICT,
	FOREIGN KEY (employee_id) REFERENCES employee(employee_id) ON DELETE RESTRICT
);


CREATE TABLE order_item(
	order_id BIGINT,
	product_id BIGINT,
	quantity INTEGER NOT NULL,
	purchase_price NUMERIC(10,2) NOT NULL,
	CONSTRAINT pk_order_item PRIMARY KEY(order_id, product_id),
	CONSTRAINT ck_order_item_quantity CHECK (quantity > 0),
	CONSTRAINT ck_order_item_purchase_price CHECK (purchase_price > 0),
	FOREIGN KEY (order_id) REFERENCES orders(order_id) ON DELETE CASCADE,
	FOREIGN KEY (product_id) REFERENCES product(product_id) ON DELETE RESTRICT
);


CREATE TABLE reception(
	reception_id BIGINT GENERATED ALWAYS AS IDENTITY,
	order_id BIGINT NOT NULL,
	employee_id BIGINT NOT NULL,
	date DATE NOT NULL DEFAULT CURRENT_DATE,
	CONSTRAINT pk_reception PRIMARY KEY(reception_id),
	CONSTRAINT uq_reception UNIQUE (order_id),
	CONSTRAINT ck_reception_date CHECK (date <= CURRENT_DATE),
	FOREIGN KEY (order_id) REFERENCES orders(order_id) ON DELETE RESTRICT,
	FOREIGN KEY (employee_id) REFERENCES employee(employee_id) ON DELETE RESTRICT
);

CREATE TABLE reception_item(
	reception_id BIGINT,
	batch_id BIGINT,
	quantity INTEGER NOT NULL,
	CONSTRAINT pk_reception_item PRIMARY KEY(reception_id, batch_id),
	CONSTRAINT ck_reception_item_quantity CHECK (quantity > 0),
	FOREIGN KEY (reception_id) REFERENCES reception(reception_id) ON DELETE RESTRICT,
	FOREIGN KEY (batch_id) REFERENCES batch(batch_id) ON DELETE RESTRICT
);


CREATE TABLE purchase(
	purchase_id BIGINT GENERATED ALWAYS AS IDENTITY,
	pharmacy_id BIGINT NOT NULL,
	employee_id BIGINT NOT NULL,
	datetime TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
	CONSTRAINT pk_purchase PRIMARY KEY(purchase_id),
	CONSTRAINT ck_purchase_datetime CHECK (datetime <= CURRENT_TIMESTAMP),
	FOREIGN KEY (pharmacy_id) REFERENCES pharmacy(pharmacy_id) ON DELETE RESTRICT,
	FOREIGN KEY (employee_id) REFERENCES employee(employee_id) ON DELETE RESTRICT
);

CREATE TABLE purchase_item(
	purchase_id BIGINT,
	batch_id BIGINT,
	quantity INTEGER NOT NULL,
	price NUMERIC(10,2) NOT NULL,
	CONSTRAINT pk_purchase_item PRIMARY KEY(purchase_id, batch_id),
	CONSTRAINT ck_purchase_item_quantity CHECK (quantity > 0),
	CONSTRAINT ck_purchase_price CHECK (price > 0),
	FOREIGN KEY (purchase_id) REFERENCES purchase(purchase_id) ON DELETE RESTRICT,
	FOREIGN KEY (batch_id) REFERENCES batch(batch_id) ON DELETE RESTRICT
);

CREATE TYPE reason AS ENUM('expired', 'damaged');

CREATE TABLE write_off(
	write_off_id BIGINT GENERATED ALWAYS AS IDENTITY,
	pharmacy_id BIGINT NOT NULL,
	batch_id BIGINT NOT NULL,
	employee_id BIGINT NOT NULL,
	date DATE NOT NULL DEFAULT CURRENT_DATE,
	reason reason NOT NULL, 
	quantity INTEGER NOT NULL,
	CONSTRAINT pk_write_off PRIMARY KEY(write_off_id),
	CONSTRAINT ck_write_off_date CHECK (date <= CURRENT_DATE),
	CONSTRAINT ck_write_off_quantity CHECK (quantity > 0),
	FOREIGN KEY (pharmacy_id) REFERENCES pharmacy(pharmacy_id) ON DELETE RESTRICT,
	FOREIGN KEY (employee_id) REFERENCES employee(employee_id) ON DELETE RESTRICT,
	FOREIGN KEY (batch_id) REFERENCES batch(batch_id) ON DELETE RESTRICT
);