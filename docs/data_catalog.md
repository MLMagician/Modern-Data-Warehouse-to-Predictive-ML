# Data Catalog for Gold Layer

## Overview
The Gold Layer contains business-ready views modeled in a **Star Schema** for reporting and analytics. It combines cleaned CRM and ERP data from the Silver Layer into two dimension views and one fact view.

---

### 1. `gold.dim_customers`
* **Purpose:** Stores customer details enriched with demographic and location data from CRM and ERP sources.
* **Granularity:** One row per unique customer.

| Column Name | Data Type | Description |
| :--- | :--- | :--- |
| `customer_key` | `INT` | Surrogate key uniquely identifying each customer record in the dimension view. |
| `customer_id` | `INT` | Original numeric ID assigned to each customer in the CRM system. |
| `customer_number` | `NVARCHAR(50)` | Alphanumeric business code used to track and reference the customer. |
| `first_name` | `NVARCHAR(50)` | Customer's first name. |
| `last_name` | `NVARCHAR(50)` | Customer's last name. |
| `country` | `NVARCHAR(50)` | Customer's country of residence (e.g., `'Australia'`, `'United States'`). |
| `marital_status` | `NVARCHAR(50)` | Customer's marital status (`'Married'`, `'Single'`, or `'n/a'`). |
| `gender` | `NVARCHAR(50)` | Standardized gender merged from CRM and ERP (`'Male'`, `'Female'`, or `'n/a'`). |
| `birthdate` | `DATE` | Customer's date of birth (`YYYY-MM-DD`). |
| `create_date` | `DATE` | Date the customer record was created in the CRM system. |

---

### 2. `gold.dim_products`
* **Purpose:** Provides details about all currently active products and their categories. Historical/discontinued product versions are filtered out.
* **Granularity:** One row per active product.

| Column Name | Data Type | Description |
| :--- | :--- | :--- |
| `product_key` | `INT` | Surrogate key uniquely identifying each product record in the dimension view. |
| `product_id` | `INT` | Internal numeric ID assigned to the product in the CRM system. |
| `product_number` | `NVARCHAR(50)` | Structured alphanumeric product code used for inventory and sales matching. |
| `product_name` | `NVARCHAR(50)` | Descriptive name of the product (including size, color, or type). |
| `category_id` | `NVARCHAR(50)` | Identifier linking the product to its high-level category. |
| `category` | `NVARCHAR(50)` | Broad product classification (e.g., `'Bikes'`, `'Components'`). |
| `subcategory` | `NVARCHAR(50)` | More detailed product grouping within the category (e.g., `'Mountain Bikes'`). |
| `maintenance` | `NVARCHAR(50)` | Indicates whether the product requires maintenance (`'Yes'` or `'No'`). |
| `cost` | `INT` | Base cost of the product in whole currency units. |
| `product_line` | `NVARCHAR(50)` | Product line classification (e.g., `'Road'`, `'Mountain'`, `'Touring'`). |
| `start_date` | `DATE` | Date the product became available for sale. |

---

### 3. `gold.fact_sales`
* **Purpose:** Stores transactional sales records connected to `dim_customers` and `dim_products` for revenue and performance analysis.
* **Granularity:** One row per product line item within a sales order.

| Column Name | Data Type | Description |
| :--- | :--- | :--- |
| `order_number` | `NVARCHAR(50)` | Alphanumeric identifier for each sales order (e.g., `'SO54496'`). |
| `product_key` | `INT` | Foreign key connecting each sale to `gold.dim_products`. |
| `customer_key` | `INT` | Foreign key connecting each sale to `gold.dim_customers`. |
| `order_date` | `DATE` | Date the order was placed. |
| `shipping_date` | `DATE` | Date the order was shipped to the customer. |
| `due_date` | `DATE` | Date payment for the order was due. |
| `sales_amount` | `INT` | Total revenue for the line item (`quantity * price`). |
| `quantity` | `INT` | Number of units ordered for the line item. |
| `price` | `INT` | Price per unit for the line item. |
