-- 1. Definición de tipos ENUM (Postgres nativo)
CREATE TYPE order_status AS ENUM ('CREATED', 'PAID', 'IN_PROGRESS', 'DELIVERED', 'CANCELED', 'REFUNDED');
CREATE TYPE payment_status AS ENUM ('PENDING', 'APPROVED', 'REJECTED', 'FAILED');
CREATE TYPE fulfillment_status AS ENUM ('PENDING', 'ASSIGNED', 'DONE', 'FAILED');

-- 2. Tablas Maestras
CREATE TABLE customers (
    id SERIAL PRIMARY KEY,
    full_name VARCHAR(100) NOT NULL,
    email VARCHAR(100) UNIQUE NOT NULL,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

CREATE TABLE sellers (
    id SERIAL PRIMARY KEY,
    store_name VARCHAR(100) NOT NULL,
    contact_email VARCHAR(100) NOT NULL,
    rating DECIMAL(3,2) CHECK (rating <= 5)
);

CREATE TABLE categories (
    id SERIAL PRIMARY KEY,
    name VARCHAR(50) NOT NULL UNIQUE,
    description TEXT
);

-- 3. Productos y Pedidos
CREATE TABLE products (
    id SERIAL PRIMARY KEY,
    seller_id INT REFERENCES sellers(id),
    category_id INT REFERENCES categories(id),
    name VARCHAR(150) NOT NULL,
    price DECIMAL(10,2) NOT NULL CHECK (price > 0),
    stock INT DEFAULT 0
);

CREATE TABLE orders (
    id SERIAL PRIMARY KEY,
    customer_id INT REFERENCES customers(id),
    current_status order_status DEFAULT 'CREATED',
    total_amount DECIMAL(10,2) DEFAULT 0,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

CREATE TABLE order_items (
    id SERIAL PRIMARY KEY,
    order_id INT REFERENCES orders(id) ON DELETE CASCADE,
    product_id INT REFERENCES products(id),
    quantity INT NOT NULL CHECK (quantity > 0),
    unit_price DECIMAL(10,2) NOT NULL
);

-- 4. Pagos y Auditoría
CREATE TABLE payments (
    id SERIAL PRIMARY KEY,
    order_id INT REFERENCES orders(id),
    status payment_status DEFAULT 'PENDING',
    amount DECIMAL(10,2) NOT NULL,
    payment_method VARCHAR(50),
    transaction_id VARCHAR(100) UNIQUE,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

CREATE TABLE order_status_history (
    id SERIAL PRIMARY KEY,
    order_id INT REFERENCES orders(id),
    from_status order_status,
    to_status order_status NOT NULL,
    changed_by VARCHAR(50),
    changed_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

-- 5. Índices para optimización
CREATE INDEX idx_order_customer ON orders(customer_id);
CREATE INDEX idx_payment_order_status ON payments(order_id, status);