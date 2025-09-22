-- A simple loan management system - database schema
-- This schema includes tables for users, roles, customers, addresses, loan products, loans, guarantors, repayment schedules, and payments.
-- It also includes indexes for performance optimization and foreign keys for data integrity.
-- Assumes MySQL as the database system.

CREATE DATABASE IF NOT EXISTS LoanManagement;
USE LoanManagement;

-- Table to store roles and users for authentication
CREATE TABLE roles (
    id INT AUTO_INCREMENT PRIMARY KEY,
    name VARCHAR(50) NOT NULL UNIQUE,
    description VARCHAR(255),
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP -- timestamp of role creation
);
-- Table to store users
CREATE TABLE users (
    id INT AUTO_INCREMENT PRIMARY KEY,
    username VARCHAR(50) NOT NULL UNIQUE,
    password_hash VARCHAR(255) NOT NULL,
    role_id INT NOT NULL,
    full_name VARCHAR(255),
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (role_id) REFERENCES roles(id)
);
-- Table to store customers
CREATE TABLE customers (
    id INT AUTO_INCREMENT PRIMARY KEY,
    customer_code VARCHAR(50) NOT NULL UNIQUE, -- Unique customer identifier for external reference
    first_name VARCHAR(100) NOT NULL,
    last_name VARCHAR(100) NOT NULL,
    dob DATE,
    national_id INT,
    phone VARCHAR(15),
    email VARCHAR(100),
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    INDEX idx_customer_name (first_name, last_name),
    INDEX idx_customer_national_id (national_id)
);
-- Table to store addresses
CREATE TABLE addresses (
    id INT AUTO_INCREMENT PRIMARY KEY,
    customer_id INT NOT NULL,
    address_line1 VARCHAR(255) NOT NULL,
    address_line2 VARCHAR(255),
    city VARCHAR(100) NOT NULL,
    subcity VARCHAR(100) NOT NULL,
    country VARCHAR(100) NOT NULL,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    FOREIGN KEY (customer_id) REFERENCES customers(id)
);

-- Table to store loan products / types
CREATE TABLE loan_products (
    id INT AUTO_INCREMENT PRIMARY KEY,
    code VARCHAR(50) NOT NULL UNIQUE,
    name VARCHAR(150) NOT NULL,
    description TEXT,
    min_amount DECIMAL(15,2) DEFAULT 0.00, -- Minimum loan amount allowed
    max_amount DECIMAL(15,2) DEFAULT 0.00, -- Maximum loan amount allowed
    interest_rate DECIMAL(6,4) NOT NULL, -- 6 digits total with 4 decimal places
    term_months INT NOT NULL, -- Loan term in months
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

-- Table to store loans
CREATE TABLE loans (
    id INT AUTO_INCREMENT PRIMARY KEY,
    loan_number VARCHAR(50) NOT NULL UNIQUE,
    customer_id INT NOT NULL,
    product_id INT NOT NULL,
    principal_amount DECIMAL(15,2) NOT NULL,
    interest_rate DECIMAL(6,4) NOT NULL,
    term_months INT NOT NULL,
    start_date DATE NOT NULL,
    maturity_date DATE NOT NULL,
    disbursement_amount DECIMAL(15,2),
    outstanding_balance DECIMAL(15,2) NOT NULL,
    status ENUM('pending', 'active', 'closed', 'defaulted') DEFAULT 'pending',
    created_by INT,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    FOREIGN KEY (customer_id) REFERENCES customers(id),
    FOREIGN KEY (product_id) REFERENCES loan_products(id),
    FOREIGN KEY (created_by) REFERENCES users(id),
    INDEX idx_loan_customer (customer_id),
    INDEX idx_loan_status (status),
    INDEX idx_loans_loan_number (loan_number)
);

-- Table to store guarantors
CREATE TABLE guarantors (
    id INT AUTO_INCREMENT PRIMARY KEY,
    loan_id INT NOT NULL,
    name VARCHAR(255) NOT NULL,
    phone VARCHAR(15),
    email VARCHAR(100),
    national_id INT,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (loan_id) REFERENCES loans(id)
);

-- Table to store repayment schedules
CREATE TABLE repayment_schedules (
    id INT AUTO_INCREMENT PRIMARY KEY,
    loan_id INT NOT NULL,
    installment_number INT NOT NULL,
    due_date DATE NOT NULL,
    principal_due DECIMAL(15,2) NOT NULL,
    interest_due DECIMAL(15,2) NOT NULL,
    penalty_due DECIMAL(15,2) DEFAULT 0.00,
    total_due DECIMAL(15,2) AS (principal_due + interest_due + penalty_due) STORED,
    status ENUM('current', 'due', 'overdue') DEFAULT 'current',
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (loan_id) REFERENCES loans(id),
    UNIQUE KEY uniq_loan_installment (loan_id, installment_number), -- for any loan installment number can't be repeated
    INDEX idx_schedule_due (due_date)
);

-- Table to store payments
CREATE TABLE payments (
    id INT AUTO_INCREMENT PRIMARY KEY,
    payment_reference VARCHAR(50) NOT NULL UNIQUE,
    loan_id INT NOT NULL,
    payment_date DATE NOT NULL,
    amount DECIMAL(15,2) NOT NULL,
    allocated_principal DECIMAL(15,2) DEFAULT 0.00,
    allocated_interest DECIMAL(15,2) DEFAULT 0.00,
    allocated_penalty DECIMAL(15,2) DEFAULT 0.00,
    method ENUM('cash', 'bank_transfer', 'mobile_money', 'cheque') NOT NULL,
    received_by INT,
    note TEXT,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (loan_id) REFERENCES loans(id),
    FOREIGN KEY (received_by) REFERENCES users(id),
    INDEX idx_payment_loan (loan_id),
    INDEX idx_payment_date (payment_date)
);
