# Smart IMS - Entity Relationship Diagram

## Database Schema (Mermaid ER Diagram)

```mermaid
erDiagram
    users ||--o{ sales : "makes"
    users ||--o{ notifications : "receives"
    users ||--o{ chatbot_logs : "interacts"
    users ||--o{ audit_log : "audits"
    categories ||--o{ products : "contains"
    products ||--o| inventory : "has"
    products ||--o{ sales_items : "appears_in"
    products ||--o{ alerts : "triggers"
    products ||--o{ ai_predictions : "predicted_by"
    sales ||--o{ sales_items : "includes"
    sales ||--o| invoices : "generates"

    users {
        int user_id PK "Primary Key"
        varchar(50) username UK "Unique"
        varchar(255) password "SHA-256 hashed"
        varchar(100) full_name
        varchar(100) email
        varchar(20) phone
        enum role "admin|staff"
        enum status "active|inactive"
        datetime created_at
        datetime last_login
    }

    categories {
        int category_id PK "Primary Key"
        varchar(100) name
        text description
        enum status "active|inactive"
        datetime created_at
    }

    products {
        int product_id PK "Primary Key"
        int category_id FK "References categories"
        varchar(100) name
        text description
        varchar(50) barcode UK "Unique"
        varchar(50) sku UK "Unique"
        decimal(10,2) unit_price
        decimal(10,2) cost_price
        int reorder_level
        varchar(255) image_url
        enum status "active|inactive"
        datetime created_at
    }

    inventory {
        int inventory_id PK "Primary Key"
        int product_id FK UK "One per product"
        int quantity
        int min_quantity
        int max_quantity
        date expiry_date
        varchar(50) batch_number
        varchar(100) location
        datetime last_updated
    }

    sales {
        int sale_id PK "Primary Key"
        int user_id FK "References users"
        varchar(50) invoice_number UK
        varchar(100) customer_name
        varchar(100) customer_email
        varchar(20) customer_phone
        decimal(12,2) total_amount
        decimal(10,2) discount
        decimal(10,2) tax
        decimal(12,2) grand_total
        enum payment_method "cash|card|online"
        datetime sale_date
    }

    sales_items {
        int item_id PK
        int sale_id FK "References sales"
        int product_id FK "References products"
        int quantity
        decimal(10,2) unit_price
        decimal(12,2) total_price
    }

    invoices {
        int invoice_id PK
        int sale_id FK UK "One per sale"
        varchar(50) invoice_number UK
        datetime invoice_date
        date due_date
        enum status "pending|paid|cancelled"
        varchar(255) pdf_path
    }

    alerts {
        int alert_id PK
        int product_id FK "References products"
        varchar(50) type "low_stock|overstock|expiring|sales_drop|prediction"
        text message
        enum severity "info|warning|critical"
        boolean is_read
        datetime created_at
    }

    ai_predictions {
        int prediction_id PK
        int product_id FK "References products"
        varchar(50) prediction_type "restock|trend|stock_analysis"
        decimal(12,2) predicted_value
        decimal(5,2) confidence_score
        int days_remaining
        int recommended_qty
        json analysis_result
        date prediction_date
    }

    notifications {
        int notification_id PK
        int user_id FK "References users"
        varchar(200) title
        text message
        varchar(50) type "info|success|warning|error"
        boolean is_read
        datetime created_at
    }

    chatbot_logs {
        int log_id PK
        int user_id FK "References users"
        text user_message
        text bot_response
        varchar(50) intent
        decimal(5,2) confidence
        datetime created_at
    }

    audit_log {
        int log_id PK
        int user_id FK "References users"
        varchar(50) action "CREATE|UPDATE|DELETE|LOGIN|LOGOUT"
        varchar(50) entity_type "product|sale|user|inventory|category"
        int entity_id
        json details
        varchar(45) ip_address
        datetime created_at
    }
```

## Table Details

| Table | Rows | Engine | Row Format | Collation |
|-------|------|--------|------------|-----------|
| users | 5 | InnoDB | Dynamic | utf8mb4_unicode_ci |
| categories | 16 | InnoDB | Dynamic | utf8mb4_unicode_ci |
| products | 63 | InnoDB | Dynamic | utf8mb4_unicode_ci |
| inventory | 63 | InnoDB | Dynamic | utf8mb4_unicode_ci |
| sales | 22+ | InnoDB | Dynamic | utf8mb4_unicode_ci |
| sales_items | 100+ | InnoDB | Dynamic | utf8mb4_unicode_ci |
| invoices | 22+ | InnoDB | Dynamic | utf8mb4_unicode_ci |
| alerts | 15+ | InnoDB | Dynamic | utf8mb4_unicode_ci |
| ai_predictions | 10+ | InnoDB | Dynamic | utf8mb4_unicode_ci |
| notifications | 8+ | InnoDB | Dynamic | utf8mb4_unicode_ci |
| chatbot_logs | 5+ | InnoDB | Dynamic | utf8mb4_unicode_ci |
| audit_log | 5+ | InnoDB | Dynamic | utf8mb4_unicode_ci |

## Key Indexes

| Index Name | Table | Column(s) | Type |
|------------|-------|-----------|------|
| PRIMARY | All | id column | BTREE |
| idx_products_category | products | category_id | BTREE |
| idx_products_barcode | products | barcode | UNIQUE |
| idx_products_sku | products | sku | UNIQUE |
| idx_sales_date | sales | sale_date | BTREE |
| idx_sales_user | sales | user_id | BTREE |
| idx_sales_items_product | sales_items | product_id | BTREE |
| idx_sales_items_sale | sales_items | sale_id | BTREE |
| idx_alerts_type | alerts | type | BTREE |
| idx_ai_predictions_type | ai_predictions | prediction_type | BTREE |
| idx_notifications_user | notifications | user_id | BTREE |
| idx_audit_user | audit_log | user_id | BTREE |
| idx_inventory_product | inventory | product_id | UNIQUE |

## Relationships Summary

1. **users (1) → sales (N)**: One user can process many sales
2. **users (1) → notifications (N)**: One user can receive many notifications
3. **users (1) → chatbot_logs (N)**: One user can have many chat interactions
4. **users (1) → audit_log (N)**: One user can have many audit entries
5. **categories (1) → products (N)**: One category can contain many products
6. **products (1) → inventory (1)**: Each product has exactly one inventory record
7. **products (1) → sales_items (N)**: A product can appear in many sale transactions
8. **products (1) → alerts (N)**: A product can trigger many alerts
9. **products (1) → ai_predictions (N)**: A product can have many AI predictions
10. **sales (1) → sales_items (N)**: A sale contains many line items
11. **sales (1) → invoices (1)**: Each sale generates exactly one invoice
