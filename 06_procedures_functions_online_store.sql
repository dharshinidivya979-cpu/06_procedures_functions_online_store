-- =====================================================================
-- MODULE 06 : PROCEDURES AND FUNCTIONS
-- MINI PROJECT : Online Store Order System
-- Concepts : create/execute procedures, IN / OUT / INOUT, functions,
--            returning values, procedure vs function, functions inside SQL
-- =====================================================================
SET SQL_SAFE_UPDATES = 0;
DROP DATABASE IF EXISTS m6_store_db;
CREATE DATABASE m6_store_db;
USE m6_store_db;

CREATE TABLE products (
    prod_id    INT PRIMARY KEY AUTO_INCREMENT,
    prod_name  VARCHAR(60) NOT NULL,
    price      DECIMAL(10,2) NOT NULL,
    stock      INT NOT NULL
);

CREATE TABLE orders (
    order_id    INT PRIMARY KEY AUTO_INCREMENT,
    customer    VARCHAR(50) NOT NULL,
    prod_id     INT NOT NULL,
    qty         INT NOT NULL,
    total       DECIMAL(12,2) NOT NULL,
    order_date  DATE NOT NULL
);

INSERT INTO products (prod_name, price, stock) VALUES
('Laptop', 55000, 10), ('Mouse', 500, 100), ('Keyboard', 1500, 50), ('Monitor', 12000, 15);

DELIMITER $$

-- ---------------------------------------------------------------------
-- FUNCTIONS (always return ONE value, can be used inside SELECT)
-- ---------------------------------------------------------------------
CREATE FUNCTION fn_get_price(p_prod_id INT)
RETURNS DECIMAL(10,2)
READS SQL DATA
BEGIN
    DECLARE v_price DECIMAL(10,2);
    SELECT price INTO v_price FROM products WHERE prod_id = p_prod_id;
    RETURN v_price;
END$$

CREATE FUNCTION fn_discount(p_total DECIMAL(12,2))
RETURNS DECIMAL(12,2)
DETERMINISTIC
BEGIN
    DECLARE v_pct DECIMAL(4,2);
    IF p_total >= 100000 THEN SET v_pct = 0.10;
    ELSEIF p_total >= 10000 THEN SET v_pct = 0.05;
    ELSE SET v_pct = 0;
    END IF;
    RETURN ROUND(p_total * v_pct, 2);
END$$

CREATE FUNCTION fn_stock_status(p_stock INT)
RETURNS VARCHAR(15)
DETERMINISTIC
BEGIN
    RETURN CASE
              WHEN p_stock = 0  THEN 'OUT OF STOCK'
              WHEN p_stock < 20 THEN 'LOW STOCK'
              ELSE 'IN STOCK'
           END;
END$$

-- ---------------------------------------------------------------------
-- PROCEDURE with IN and OUT parameters
-- ---------------------------------------------------------------------
CREATE PROCEDURE sp_add_product(IN p_name VARCHAR(60), IN p_price DECIMAL(10,2),
                                IN p_stock INT, OUT p_new_id INT)
BEGIN
    INSERT INTO products (prod_name, price, stock) VALUES (p_name, p_price, p_stock);
    SET p_new_id = LAST_INSERT_ID();
END$$

-- PROCEDURE using a function, returning a status through OUT
CREATE PROCEDURE sp_place_order(IN p_customer VARCHAR(50), IN p_prod_id INT,
                                IN p_qty INT, OUT p_status VARCHAR(100))
BEGIN
    DECLARE v_stock INT;
    DECLARE v_price DECIMAL(10,2);
    DECLARE v_gross DECIMAL(12,2);
    DECLARE v_final DECIMAL(12,2);

    SELECT stock INTO v_stock FROM products WHERE prod_id = p_prod_id;

    IF v_stock IS NULL THEN
        SET p_status = 'FAILED: product not found';
    ELSEIF p_qty <= 0 THEN
        SET p_status = 'FAILED: quantity must be positive';
    ELSEIF v_stock < p_qty THEN
        SET p_status = CONCAT('FAILED: only ', v_stock, ' in stock');
    ELSE
        SET v_price = fn_get_price(p_prod_id);
        SET v_gross = v_price * p_qty;
        SET v_final = v_gross - fn_discount(v_gross);

        INSERT INTO orders (customer, prod_id, qty, total, order_date)
        VALUES (p_customer, p_prod_id, p_qty, v_final, CURDATE());

        UPDATE products SET stock = stock - p_qty WHERE prod_id = p_prod_id;
        SET p_status = CONCAT('SUCCESS: order total = ', v_final);
    END IF;
END$$

-- PROCEDURE with INOUT parameter : value goes in, modified value comes out
CREATE PROCEDURE sp_apply_price_hike(INOUT p_price DECIMAL(10,2), IN p_percent DECIMAL(5,2))
BEGIN
    SET p_price = ROUND(p_price + (p_price * p_percent / 100), 2);
END$$

-- PROCEDURE returning a result set
CREATE PROCEDURE sp_sales_summary()
BEGIN
    SELECT p.prod_name, SUM(o.qty) AS units_sold, SUM(o.total) AS revenue
    FROM orders o JOIN products p ON p.prod_id = o.prod_id
    GROUP BY p.prod_name
    ORDER BY revenue DESC;
END$$

DELIMITER ;

-- ---------------------------------------------------------------------
-- RUN : executing procedures
-- ---------------------------------------------------------------------
CALL sp_add_product('Headphones', 2500, 30, @new_id);
SELECT @new_id AS new_product_id;

CALL sp_place_order('Arun',  1, 2,  @status); SELECT @status AS result;
CALL sp_place_order('Bala',  2, 10, @status); SELECT @status AS result;
CALL sp_place_order('Chitra',4, 99, @status); SELECT @status AS result;   -- not enough stock
CALL sp_place_order('Deepa', 77, 1, @status); SELECT @status AS result;   -- no such product

SET @price = 1000;
CALL sp_apply_price_hike(@price, 15);
SELECT @price AS price_after_hike;                                        -- INOUT result

CALL sp_sales_summary();

-- ---------------------------------------------------------------------
-- RUN : calling functions inside SQL statements
-- ---------------------------------------------------------------------
SELECT prod_name, price, stock, fn_stock_status(stock) AS stock_status FROM products;
SELECT order_id, customer, total, fn_discount(total) AS discount_on_this_total FROM orders;
SELECT prod_name FROM products WHERE fn_get_price(prod_id) > 10000;
SELECT fn_get_price(1) AS laptop_price, fn_discount(150000) AS discount_150k;

-- ---------------------------------------------------------------------
-- PROCEDURE vs FUNCTION (for the video)
-- Procedure : CALL name(); 0..many results; IN/OUT/INOUT; can do COMMIT/ROLLBACK
-- Function  : used in SELECT/WHERE; returns exactly ONE value; IN only; no result sets
-- ---------------------------------------------------------------------
