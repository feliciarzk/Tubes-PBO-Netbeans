-- Schema MySQL opsional jika ingin menjalankan dengan MySQL di NetBeans Services
CREATE DATABASE IF NOT EXISTS swash_db CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci;
USE swash_db;

CREATE TABLE IF NOT EXISTS users (
    id INT AUTO_INCREMENT PRIMARY KEY,
    code VARCHAR(20),
    name VARCHAR(255) NOT NULL,
    email VARCHAR(255) NOT NULL UNIQUE,
    password VARCHAR(255) NOT NULL,
    role VARCHAR(50) NOT NULL DEFAULT 'customer',
    phone VARCHAR(50),
    address TEXT,
    vehicle VARCHAR(100),
    plate VARCHAR(50),
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP
);

CREATE TABLE IF NOT EXISTS orders (
    id INT AUTO_INCREMENT PRIMARY KEY,
    code VARCHAR(30) UNIQUE,
    customer_id INT NOT NULL,
    driver_id INT NULL,
    service VARCHAR(50) NOT NULL,
    delivery_type VARCHAR(50) NOT NULL DEFAULT 'antar_jemput',
    address_type VARCHAR(50) NOT NULL DEFAULT 'profil',
    address TEXT NOT NULL,
    lat DECIMAL(10,7) NULL,
    lng DECIMAL(10,7) NULL,
    pickup_date DATE NULL,
    pickup_time VARCHAR(50) NULL,
    weight DECIMAL(5,2) NULL,
    driver_weight DECIMAL(5,2) NULL,
    weighed_at DATETIME NULL,
    approved_at DATETIME NULL,
    price INT NULL,
    status VARCHAR(50) NOT NULL DEFAULT 'menunggu_pickup',
    payment_method VARCHAR(50) NULL,
    payment_status VARCHAR(50) NULL,
    payment_proof VARCHAR(255) NULL,
    payment_sender VARCHAR(255) NULL,
    payment_note VARCHAR(255) NULL,
    payment_reject_reason VARCHAR(255) NULL,
    paid_at DATETIME NULL,
    source VARCHAR(20) NOT NULL DEFAULT 'online',
    customer_name VARCHAR(255) NULL,
    customer_phone VARCHAR(50) NULL,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    CONSTRAINT fk_orders_customer FOREIGN KEY (customer_id) REFERENCES users(id) ON DELETE CASCADE,
    CONSTRAINT fk_orders_driver FOREIGN KEY (driver_id) REFERENCES users(id) ON DELETE SET NULL
);
