🚚 Crudzaso Delivery Ops (CDO) — SQL Activity

A complete relational database model for an internal delivery and order management system for a digital marketplace. Built as a full SQL exercise covering DDL, DML, DQL, and advanced queries.
🗂️ Table of Contents

    Context

    Repository Structure

    Entity-Relationship Diagram

    Entities & Attributes

    Normalization

    Compatibility & Setup

    Investigation

    Queries Overview

    Indexes

    PLUS Extras

Context

Crudzaso Delivery Ops (CDO) is an internal module to manage orders from a digital marketplace (templates, audits, mentorships, support packages, etc.). The system handles:

    Customer and seller registration

    Category and product management

    Orders with multiple items

    Payment processing (including retries and failures)

    Fulfillment (operational delivery tracking)

    Full order status history for auditing

Repository Structure
📁 crudzaso-delivery-ops/
├── README.md
└── sql/
    ├── 01_ddl.sql       # Table creation, constraints, indexes, enums
    ├── 02_dml.sql       # Inserts, updates, deletes
    ├── 03_dql.sql       # Queries: basic, joins, subqueries, CTEs, window functions
    └── 04_plus.sql      # View, stored procedure (optional)

Entity-Relationship Diagram
customers ──< orders ──< order_items >── products >── sellers
                  │                          │
                  │                      categories
                  ├──< payments
                  ├──< fulfillments
                  └──< order_status_history

Cardinalities:

| Relationship               | Type  |
| -------------------------- | ----- |
| Customer → Orders          | 1 : N |
| Order → OrderItems         | 1 : N |
| OrderItem → Product        | N : 1 |
| Product → Seller           | N : 1 |
| Product → Category         | N : 1 |
| Order → Payments           | 1 : N |
| Order → Fulfillment        | 1 : 1 |
| Order → OrderStatusHistory | 1 : N |

Entities & Attributes
customers

| Column     | Type                        | Constraints      |
| ---------- | --------------------------- | ---------------- |
| id         | SERIAL / INT AUTO_INCREMENT | PK               |
| full_name  | VARCHAR(100)                | NOT NULL         |
| email      | VARCHAR(100)                | NOT NULL, UNIQUE |
| phone      | VARCHAR(20)                 | NULL             |
| created_at | TIMESTAMP                   | DEFAULT NOW()    |

sellers
| Column        | Type                        | Constraints      |
| ------------- | --------------------------- | ---------------- |
| id            | SERIAL / INT AUTO_INCREMENT | PK               |
| business_name | VARCHAR(100)                | NOT NULL         |
| email         | VARCHAR(100)                | NOT NULL, UNIQUE |
| created_at    | TIMESTAMP                   | DEFAULT NOW()    |

categories
| Column      | Type                        | Constraints      |
| ----------- | --------------------------- | ---------------- |
| id          | SERIAL / INT AUTO_INCREMENT | PK               |
| name        | VARCHAR(50)                 | NOT NULL, UNIQUE |
| description | TEXT                        | NULL             |

products
| Column      | Type                        | Constraints                     |
| ----------- | --------------------------- | ------------------------------- |
| id          | SERIAL / INT AUTO_INCREMENT | PK                              |
| name        | VARCHAR(100)                | NOT NULL                        |
| price       | DECIMAL(10,2)               | NOT NULL, CHECK >= 0            |
| stock       | INT                         | NOT NULL, DEFAULT 0, CHECK >= 0 |
| seller_id   | INT                         | FK → sellers                    |
| category_id | INT                         | FK → categories                 |
| created_at  | TIMESTAMP                   | DEFAULT NOW()                   |

orders
| Column       | Type                        | Constraints         |
| ------------ | --------------------------- | ------------------- |
| id           | SERIAL / INT AUTO_INCREMENT | PK                  |
| order_number | VARCHAR(20)                 | NOT NULL, UNIQUE    |
| status       | ENUM / order_status         | DEFAULT 'CREATED'   |
| total        | DECIMAL(10,2)               | NOT NULL, DEFAULT 0 |
| customer_id  | INT                         | FK → customers      |
| created_at   | TIMESTAMP                   | DEFAULT NOW()       |

Order statuses: CREATED, PAID, IN_PROGRESS, DELIVERED, CANCELED, REFUNDED
order_items
| Column     | Type                        | Constraints         |
| ---------- | --------------------------- | ------------------- |
| id         | SERIAL / INT AUTO_INCREMENT | PK                  |
| order_id   | INT                         | FK → orders         |
| product_id | INT                         | FK → products       |
| quantity   | INT                         | NOT NULL, CHECK > 0 |
| unit_price | DECIMAL(10,2)               | NOT NULL            |

payments
| Column       | Type                        | Constraints   |
| ------------ | --------------------------- | ------------- |
| id           | SERIAL / INT AUTO_INCREMENT | PK            |
| order_id     | INT                         | FK → orders   |
| amount       | DECIMAL(10,2)               | NOT NULL      |
| method       | ENUM / payment_method       | NOT NULL      |
| status       | ENUM / payment_status       | NOT NULL      |
| attempted_at | TIMESTAMP                   | DEFAULT NOW() |

Payment statuses: PENDING, APPROVED, FAILED, REFUNDED
Payment methods: CREDIT_CARD, DEBIT_CARD, PSE, NEQUI, PAYPAL

    ⚠️ Business rule: Only 1 approved payment is allowed per order.

fulfillments
| Column       | Type                        | Constraints         |
| ------------ | --------------------------- | ------------------- |
| id           | SERIAL / INT AUTO_INCREMENT | PK                  |
| order_id     | INT                         | FK → orders, UNIQUE |
| status       | ENUM / fulfillment_status   | DEFAULT 'PENDING'   |
| assigned_at  | TIMESTAMP                   | NULL                |
| completed_at | TIMESTAMP                   | NULL                |
| notes        | TEXT                        | NULL                |

Fulfillment statuses: PENDING, ASSIGNED, DONE, FAILED
order_status_history
| Column      | Type                        | Constraints   |
| ----------- | --------------------------- | ------------- |
| id          | SERIAL / INT AUTO_INCREMENT | PK            |
| order_id    | INT                         | FK → orders   |
| from_status | VARCHAR(20)                 | NULL          |
| to_status   | VARCHAR(20)                 | NOT NULL      |
| changed_at  | TIMESTAMP                   | DEFAULT NOW() |
| changed_by  | VARCHAR(100)                | NOT NULL      |

Normalization

The schema follows Third Normal Form (3NF):

    1NF: All columns are atomic; no repeating groups. order_items resolves the multi-product-per-order relationship.

    2NF: Every non-key column depends entirely on its primary key. Product price is stored in order_items.unit_price to avoid dependency on an order (snapshot pricing).

    3NF: No transitive dependencies. seller and category data live in their own tables — products only stores their foreign keys.

Key design decisions

| Decision                                | Justification                                                                     |
| --------------------------------------- | --------------------------------------------------------------------------------- |
| Separate fulfillments table             | Fulfillment is an operational concern, independent of payment logic               |
| unit_price in order_items               | Captures price at time of purchase; product price can change later                |
| order_status_history separate table     | Enables full audit trail without polluting orders with multiple timestamp columns |
| ENUMs for statuses                      | Prevents invalid values at the DB level; statuses are closed, known sets          |
| payments allows multiple rows per order | Supports retry logic; a CHECK/constraint enforces max 1 approved                  |

Compatibility & Setup
| Engine     | Min Version | Notes                                                               |
| ---------- | ----------- | ------------------------------------------------------------------- |
| MySQL      | 8.0+        | Use ENUM(...) for status types, AUTO_INCREMENT for PKs              |
| PostgreSQL | 14+         | Use CREATE TYPE ... AS ENUM, SERIAL or GENERATED ALWAYS AS IDENTITY |

MySQL:
CREATE DATABASE cdo;
USE cdo;
-- Run: 01_ddl.sql → 02_dml.sql → 03_dql.sql

PostgreSQL:
CREATE DATABASE cdo;
\c cdo
-- Run: 01_ddl.sql → 02_dml.sql → 03_dql.sql

⚠️ Both engine versions are included. Make sure to run the correct file for your environment.

Investigation
🔄 What is a Migration?

A migration is a versioned, incremental script that modifies a database schema in a controlled and reproducible way. Instead of manually running raw SQL on every environment, migrations are tracked files (e.g., V1__create_users.sql) that a tool applies in order.

Why use migrations instead of manual scripts?

    Versioning: Every schema change is tracked in history, just like Git commits.

    Team collaboration: Everyone runs the same migrations in the same order — no "it works on my machine" schema drift.

    Rollbacks: Many tools support down migrations to revert a change safely.

    CI/CD integration: Migrations run automatically on deploy, keeping staging and production in sync.

Example scenario:
Developer A adds a discount column to products. Without migrations, Developer B might never know. With migrations, the next time Developer B pulls and runs migrate up, the column appears automatically.

Popular tools: Flyway, Liquibase, Prisma Migrate, TypeORM migrations, Django migrations, Laravel migrations.
🌱 What is a Seed?

A seed is a script that populates a database with initial or test data. It runs after migrations have created the schema.

Types of seed data:

| Type          | Description                    | Example                        |
| ------------- | ------------------------------ | ------------------------------ |
| Test data     | Fake data for development/QA   | Random customers, dummy orders |
| Initial data  | Required for the app to work   | Default categories, admin user |
| Business data | Real production data (imports) | Product catalog migration      |

When to use seeds:

    ✅ Setting up a local dev environment quickly

    ✅ Populating required lookup tables (categories, roles, statuses)

    ✅ Running automated tests with known data

    ❌ Do NOT seed sensitive or real user data in non-production environments

    ❌ Avoid seeds that depend on a specific execution order without explicit handling

Seeds in CI/CD:
In a pipeline, migrations run first to build the schema, then seeds populate required data — ensuring every environment (dev, staging, test) starts from the same clean, consistent state.
Queries Overview
A. Operational Reports (03_dql.sql)

| # | Description                                               | Tables Involved                             |
| - | --------------------------------------------------------- | ------------------------------------------- |
| 1 | Order summary: id, customer, items count, total           | orders + order_items + customers            |
| 2 | Top 3 best-selling products (qty & revenue)               | products + order_items + orders             |
| 3 | Top 3 sellers by revenue (approved payments only)         | sellers + products + order_items + payments |
| 4 | Frequent customers: 2+ paid orders + total spent          | customers + orders + payments + order_items |
| 5 | Inconsistent orders (PAID without approved payment, etc.) | orders + payments                           |

B. Advanced Queries
| # | Description                               | Technique                                       |
| - | ----------------------------------------- | ----------------------------------------------- |
| 6 | Last real status per order (from history) | CTE + ROW_NUMBER()                              |
| 7 | Products never sold                       | LEFT JOIN + IS NULL                             |
| 8 | Average ticket per category               | Subquery + AVG                                  |
| 9 | Monthly customer ranking by spending      | Window function RANK() OVER(PARTITION BY month) |

Indexes:

-- Index 1: Speed up order lookups by customer
CREATE INDEX idx_orders_customer_id ON orders(customer_id);

-- Index 2: Speed up payment filtering by order and status
CREATE INDEX idx_payments_order_status ON payments(order_id, status);

| Index                     | Optimizes                             | Reason                                              |
| ------------------------- | ------------------------------------- | --------------------------------------------------- |
| idx_orders_customer_id    | Queries filtering orders by customer  | High-frequency join in reports and customer history |
| idx_payments_order_status | Approved payment validation per order | Used every time a payment is registered or audited  |

PLUS Extras (04_plus.sql)
View: vw_order_summary

Returns a consolidated view with: order_id, customer_name, status, total_amount, approved_payment_date.
Stored Procedure: sp_register_payment

sql
sp_register_payment(p_order_id, p_amount, p_method)

    Inserts the payment record

    Validates that no approved payment already exists for that order

    If approved: updates orders.status → PAID and inserts into order_status_history

Compatible with MySQL 8.0+ and PostgreSQL 14+. Run scripts in order: 01_ddl → 02_dml → 03_dql → 04_plus.

Made By:
Juan Eduardo Zorrilla Chavez
GitHub: HeroLeni
Telegram: KaenNoYami