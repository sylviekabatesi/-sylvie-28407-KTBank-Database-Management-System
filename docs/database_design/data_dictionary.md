
# KTBank Data Dictionary

## 1. USERS Table

| Column | Data Type | Constraint | Description |
|---|---|---|---|
| user_id | NUMBER | Primary Key | Unique user identifier |
| full_name | VARCHAR2(100) | NOT NULL | User's full name |
| email | VARCHAR2(100) | UNIQUE, NOT NULL | User's email address |
| phone | VARCHAR2(15) | Optional | User's phone number |
| created_at | DATE | Default date | Date the user was created |

## 2. ACCOUNTS Table

| Column | Data Type | Constraint | Description |
|---|---|---|---|
| account_id | NUMBER | Primary Key | Unique account identifier |
| user_id | NUMBER | Foreign Key | Account owner |
| balance | NUMBER | CHECK balance >= 0 | Current account balance |
| currency_code | VARCHAR2 | Foreign Key | Account currency |
| created_at | DATE | Default date | Account creation date |

## 3. TRANSACTIONS Table

| Column | Data Type | Constraint | Description |
|---|---|---|---|
| transaction_id | NUMBER | Primary Key | Unique transaction identifier |
| account_id | NUMBER | Foreign Key | Related bank account |
| transaction_type | VARCHAR2(20) | CHECK constraint | Deposit, withdrawal, or transfer |
| amount | NUMBER | CHECK amount > 0 | Transaction amount |
| transaction_date | DATE | Date default | Transaction date |
| details | VARCHAR2 | Optional | Additional transaction information |

## 4. CURRENCIES Table

| Column | Data Type | Constraint | Description |
|---|---|---|---|
| currency_code | VARCHAR2 | Primary Key | Unique currency code |
| name | VARCHAR2 | Required | Currency name |
| symbol | VARCHAR2 | Optional | Currency symbol |

## 5. EXCHANGERATES Table

| Column | Data Type | Constraint | Description |
|---|---|---|---|
| rate_id | NUMBER | Primary Key | Unique exchange-rate identifier |
| from_currency | VARCHAR2 | Foreign Key | Source currency |
| to_currency | VARCHAR2 | Foreign Key | Target currency |
| rate | NUMBER | CHECK rate > 0 | Exchange rate |
| currency pair | — | UNIQUE | Prevents duplicate currency pairs |

## 6. Relationships

- One user can own many accounts.
- One currency can be used by many accounts.
- One account can have many transactions.
- One currency can appear in many exchange-rate records as the source currency.
- One currency can appear in many exchange-rate records as the target currency.
