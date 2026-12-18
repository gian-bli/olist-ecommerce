CREATE DATABASE IF NOT EXISTS olist_ecommerce
  CHARACTER SET utf8mb4
  COLLATE utf8mb4_unicode_ci;

USE olist_ecommerce;

DROP TABLE IF EXISTS product_category_name_translation;
DROP TABLE IF EXISTS olist_geolocation_dataset;
DROP TABLE IF EXISTS olist_order_reviews_dataset;
DROP TABLE IF EXISTS olist_order_payments_dataset;
DROP TABLE IF EXISTS olist_order_items_dataset;
DROP TABLE IF EXISTS olist_products_dataset;
DROP TABLE IF EXISTS olist_sellers_dataset;
DROP TABLE IF EXISTS olist_customers_dataset;
DROP TABLE IF EXISTS olist_orders_dataset;

CREATE TABLE olist_orders_dataset (
    order_id CHAR(32) NOT NULL,
    customer_id CHAR(32) NOT NULL,
    order_status VARCHAR(20) NOT NULL,
    order_purchase_timestamp DATETIME NOT NULL,
    order_approved_at DATETIME NULL,
    order_delivered_carrier_date DATETIME NULL,
    order_delivered_customer_date DATETIME NULL,
    order_estimated_delivery_date DATETIME NULL,
    PRIMARY KEY (order_id),
    INDEX idx_orders_customer (customer_id),
    INDEX idx_orders_purchase (order_purchase_timestamp),
    INDEX idx_orders_status (order_status)
) ENGINE=InnoDB;

CREATE TABLE olist_customers_dataset (
    customer_id CHAR(32) NOT NULL,
    customer_unique_id CHAR(32) NOT NULL,
    customer_zip_code_prefix CHAR(5) NOT NULL,
    customer_city VARCHAR(100) NOT NULL,
    customer_state CHAR(2) NOT NULL,
    PRIMARY KEY (customer_id),
    INDEX idx_customers_unique (customer_unique_id),
    INDEX idx_customers_state (customer_state)
) ENGINE=InnoDB;

CREATE TABLE olist_order_items_dataset (
    order_id CHAR(32) NOT NULL,
    order_item_id INT NOT NULL,
    product_id CHAR(32) NOT NULL,
    seller_id CHAR(32) NOT NULL,
    shipping_limit_date DATETIME NOT NULL,
    price DECIMAL(10,2) NOT NULL,
    freight_value DECIMAL(10,2) NOT NULL,
    PRIMARY KEY (order_id, order_item_id),
    INDEX idx_items_product (product_id),
    INDEX idx_items_seller (seller_id)
) ENGINE=InnoDB;

CREATE TABLE olist_products_dataset (
    product_id CHAR(32) NOT NULL,
    product_category_name VARCHAR(100) NULL,
    product_name_lenght INT NULL,
    product_description_lenght INT NULL,
    product_photos_qty INT NULL,
    product_weight_g INT NULL,
    product_length_cm INT NULL,
    product_height_cm INT NULL,
    product_width_cm INT NULL,
    PRIMARY KEY (product_id),
    INDEX idx_products_category (product_category_name)
) ENGINE=InnoDB;

CREATE TABLE olist_sellers_dataset (
    seller_id CHAR(32) NOT NULL,
    seller_zip_code_prefix CHAR(5) NOT NULL,
    seller_city VARCHAR(100) NOT NULL,
    seller_state CHAR(2) NOT NULL,
    PRIMARY KEY (seller_id),
    INDEX idx_sellers_state (seller_state)
) ENGINE=InnoDB;

CREATE TABLE olist_order_payments_dataset (
    order_id CHAR(32) NOT NULL,
    payment_sequential INT NOT NULL,
    payment_type VARCHAR(30) NOT NULL,
    payment_installments INT NOT NULL,
    payment_value DECIMAL(10,2) NOT NULL,
    PRIMARY KEY (order_id, payment_sequential),
    INDEX idx_payments_type (payment_type)
) ENGINE=InnoDB;

CREATE TABLE olist_order_reviews_dataset (
    review_row_id INT NOT NULL AUTO_INCREMENT,
    review_id CHAR(32) NOT NULL,
    order_id CHAR(32) NOT NULL,
    review_score TINYINT NOT NULL,
    review_comment_title VARCHAR(255) NULL,
    review_comment_message TEXT NULL,
    review_creation_date DATETIME NOT NULL,
    review_answer_timestamp DATETIME NOT NULL,
    PRIMARY KEY (review_row_id),
    INDEX idx_reviews_id (review_id),
    INDEX idx_reviews_order (order_id),
    INDEX idx_reviews_score (review_score)
) ENGINE=InnoDB;

CREATE TABLE olist_geolocation_dataset (
    geolocation_zip_code_prefix CHAR(5) NOT NULL,
    geolocation_lat DECIMAL(12,8) NOT NULL,
    geolocation_lng DECIMAL(12,8) NOT NULL,
    geolocation_city VARCHAR(100) NOT NULL,
    geolocation_state CHAR(2) NOT NULL,
    INDEX idx_geolocation_zip (geolocation_zip_code_prefix),
    INDEX idx_geolocation_state (geolocation_state)
) ENGINE=InnoDB;

CREATE TABLE product_category_name_translation (
    product_category_name VARCHAR(100) NOT NULL,
    product_category_name_english VARCHAR(100) NOT NULL,
    PRIMARY KEY (product_category_name)
) ENGINE=InnoDB;


-- Relaciones principales agregadas después de crear todas las tablas.
ALTER TABLE olist_orders_dataset
    ADD CONSTRAINT fk_orders_customer
    FOREIGN KEY (customer_id)
    REFERENCES olist_customers_dataset(customer_id);

ALTER TABLE olist_order_items_dataset
    ADD CONSTRAINT fk_items_order
    FOREIGN KEY (order_id)
    REFERENCES olist_orders_dataset(order_id);

ALTER TABLE olist_order_items_dataset
    ADD CONSTRAINT fk_items_product
    FOREIGN KEY (product_id)
    REFERENCES olist_products_dataset(product_id);

ALTER TABLE olist_order_items_dataset
    ADD CONSTRAINT fk_items_seller
    FOREIGN KEY (seller_id)
    REFERENCES olist_sellers_dataset(seller_id);

ALTER TABLE olist_order_payments_dataset
    ADD CONSTRAINT fk_payments_order
    FOREIGN KEY (order_id)
    REFERENCES olist_orders_dataset(order_id);

ALTER TABLE olist_order_reviews_dataset
    ADD CONSTRAINT fk_reviews_order
    FOREIGN KEY (order_id)
    REFERENCES olist_orders_dataset(order_id);
