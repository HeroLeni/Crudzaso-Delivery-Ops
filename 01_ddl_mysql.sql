-- Creación de la base de datos
CREATE DATABASE IF NOT EXISTS crudzaso_cdo;
USE crudzaso_cdo;

-- 1. Tablas Maestras
CREATE TABLE customers (
    id INT AUTO_INCREMENT PRIMARY KEY,
    full_name VARCHAR(100) NOT NULL,
    email VARCHAR(100) UNIQUE NOT NULL,
    created_at DATETIME DEFAULT CURRENT_TIMESTAMP
);

CREATE TABLE sellers (
    id INT AUTO_INCREMENT PRIMARY KEY,
    store_name VARCHAR(100) NOT NULL,
    contact_email VARCHAR(100) NOT NULL,
    rating DECIMAL(3,2) DEFAULT 0.00
);

CREATE TABLE categories (
    id INT AUTO_INCREMENT PRIMARY KEY,
    name VARCHAR(50) NOT NULL UNIQUE,
    description TEXT
);

-- 2. Productos y Pedidos
CREATE TABLE products (
    id INT AUTO_INCREMENT PRIMARY KEY,
    seller_id INT,
    category_id INT,
    name VARCHAR(150) NOT NULL,
    price DECIMAL(10,2) NOT NULL,
    stock INT DEFAULT 0,
    CONSTRAINT fk_prod_seller FOREIGN KEY (seller_id) REFERENCES sellers(id),
    CONSTRAINT fk_prod_cat FOREIGN KEY (category_id) REFERENCES categories(id)
);

CREATE TABLE orders (
    id INT AUTO_INCREMENT PRIMARY KEY,
    customer_id INT,
    current_status ENUM('CREATED', 'PAID', 'IN_PROGRESS', 'DELIVERED', 'CANCELED', 'REFUNDED') DEFAULT 'CREATED',
    total_amount DECIMAL(10,2) DEFAULT 0,
    created_at DATETIME DEFAULT CURRENT_TIMESTAMP,
    CONSTRAINT fk_order_cust FOREIGN KEY (customer_id) REFERENCES customers(id)
);

CREATE TABLE order_items (
    id INT AUTO_INCREMENT PRIMARY KEY,
    order_id INT,
    product_id INT,
    quantity INT NOT NULL,
    unit_price DECIMAL(10,2) NOT NULL,
    CONSTRAINT fk_item_order FOREIGN KEY (order_id) REFERENCES orders(id) ON DELETE CASCADE,
    CONSTRAINT fk_item_prod FOREIGN KEY (product_id) REFERENCES products(id)
);

-- 3. Pagos y Seguimiento
CREATE TABLE payments (
    id INT AUTO_INCREMENT PRIMARY KEY,
    order_id INT,
    status ENUM('PENDING', 'APPROVED', 'REJECTED', 'FAILED') DEFAULT 'PENDING',
    amount DECIMAL(10,2) NOT NULL,
    payment_method VARCHAR(50),
    transaction_id VARCHAR(100) UNIQUE,
    created_at DATETIME DEFAULT CURRENT_TIMESTAMP,
    CONSTRAINT fk_pay_order FOREIGN KEY (order_id) REFERENCES orders(id)
);

CREATE TABLE fulfillment (
    id INT AUTO_INCREMENT PRIMARY KEY,
    order_id INT,
    status ENUM('PENDING', 'ASSIGNED', 'DONE', 'FAILED') DEFAULT 'PENDING',
    assigned_to VARCHAR(100),
    updated_at DATETIME DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    CONSTRAINT fk_full_order FOREIGN KEY (order_id) REFERENCES orders(id)
);

CREATE TABLE order_status_history (
    id INT AUTO_INCREMENT PRIMARY KEY,
    order_id INT,
    from_status ENUM('CREATED', 'PAID', 'IN_PROGRESS', 'DELIVERED', 'CANCELED', 'REFUNDED'),
    to_status ENUM('CREATED', 'PAID', 'IN_PROGRESS', 'DELIVERED', 'CANCELED', 'REFUNDED') NOT NULL,
    changed_by VARCHAR(50),
    changed_at DATETIME DEFAULT CURRENT_TIMESTAMP,
    CONSTRAINT fk_hist_order FOREIGN KEY (order_id) REFERENCES orders(id)
);

-- 4. Índices
CREATE INDEX idx_order_customer ON orders(customer_id);
CREATE INDEX idx_payment_order_status ON payments(order_id, status);