# Loan Management System - Database Schema

## 📌 Project Overview
This project provides a **relational database schema** for a Loan Management System using **MySQL**.  
It includes well-structured tables, proper constraints, and clearly defined relationships to manage users, customers, loans, repayments, and payments.

---

## 🗄️ Database Structure

### 1. `roles`
- Stores user roles (e.g., admin, loan officer, cashier).
- Fields: `id`, `name`, `description`, `created_at`.

### 2. `users`
- Stores application users for authentication and auditing.
- Linked to `roles` (each user has one role).
- Fields: `id`, `username`, `password_hash`, `role_id`, `full_name`, `created_at`.

### 3. `customers`
- Stores customer information.
- Each customer may have multiple addresses and multiple loans.
- Fields: `id`, `customer_code`, `first_name`, `last_name`, `dob`, `national_id`, `phone`, `email`, `created_at`.

### 4. `addresses`
- Stores customer addresses (One-to-Many relationship with customers).
- Fields: `id`, `customer_id`, `address_line1`, `address_line2`, `city`, `subcity`, `country`, `created_at`, `updated_at`.

### 5. `loan_products`
- Stores loan product definitions (e.g., personal loan, business loan).
- Defines terms and interest rate structure.
- Fields: `id`, `code`, `name`, `description`, `min_amount`, `max_amount`, `interest_rate`, `term_months`, `created_at`.

### 6. `loans`
- Stores loan applications and disbursed loans.
- Linked to `customers`, `loan_products`, and `users`.
- Fields: `id`, `loan_number`, `customer_id`, `product_id`, `principal_amount`, `interest_rate`, `term_months`, `start_date`, `maturity_date`, `disbusement_amount`, `outstanding_balance`, `status`, `created_by`, `created_at`, `updated_at`.

### 7. `guarantors`
- Stores guarantor information for loans.
- Linked to `loans`.
- Fields: `id`, `loan_id`, `name`, `phone`, `email`, `national_id`, `created_at`.

### 8. `repayment_schedules`
- Stores repayment plan per loan, with installment tracking.
- Unique constraint ensures each `(loan_id, installment_number)` is unique.
- Fields: `id`, `loan_id`, `installment_number`, `due_date`, `principal_due`, `interest_due`, `penalty_due`, `total_due`, `status`, `created_at`.

### 9. `payments`
- Stores loan payments made by customers.
- Linked to `loans` and `users`.
- Fields: `id`, `payment_reference`, `loan_id`, `payment_date`, `amount`, `allocated_principal`, `allocated_interest`, `allocated_penalty`, `method`, `received_by`, `note`, `created_at`.

---

## 🔗 Relationships
- **One-to-Many**
  - `roles → users`
  - `customers → addresses`
  - `customers → loans`
  - `loans → repayment_schedules`
  - `loans → guarantors`
  - `loans → payments`
- **Many-to-One**
  - `users → roles`
  - `loans → customers`
  - `loans → loan_products`
  - `payments → users`
- **Unique Constraints**
  - `customer_code` in `customers`
  - `loan_number` in `loans`
  - `(loan_id, installment_number)` in `repayment_schedules`

---

## ⚙️ Setup Instructions
1. Ensure MySQL is installed and running.
2. Run the SQL script file:
   ```bash
   mysql -u <username> -p < loan_management.sql
   ```
3. The database `LoanManagement` will be created with all required tables.

---

## 📝 Notes & Assumptions
- All tables use **InnoDB engine** (default in MySQL) for transaction support and referential integrity.
- Timestamps (`created_at`, `updated_at`) are included for auditing and tracking.
- **Character set `utf8mb4`** is recommended for full Unicode (e.g., emojis, special characters), though not explicitly set in the schema.

---

## ✅ Deliverables
- `loan_management.sql` → SQL schema file with all tables and relationships.
- `README.md` → Documentation of database design and usage.

---

## Note
This database is created for educational purposes.
