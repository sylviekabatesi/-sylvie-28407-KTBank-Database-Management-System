-- ==========================================
-- KTBANK DATABASE MANAGEMENT SYSTEM
-- DATABASE SCHEMA
-- Oracle Database 21c
-- ==========================================

-- 1. CURRENCIES
CREATE TABLE CURRENCIES (
    currency_code VARCHAR2(3) PRIMARY KEY,
    name VARCHAR2(50) NOT NULL,
    symbol VARCHAR2(10)
);

-- 2. USERS
CREATE TABLE USERS (
    user_id NUMBER GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    full_name VARCHAR2(100) NOT NULL,
    email VARCHAR2(100) UNIQUE NOT NULL,
    phone VARCHAR2(15),
    created_at DATE DEFAULT SYSDATE
);

-- 3. ACCOUNTS
CREATE TABLE ACCOUNTS (
    account_id NUMBER GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    user_id NUMBER NOT NULL,
    balance NUMBER(15,2) DEFAULT 0 NOT NULL,
    currency_code VARCHAR2(3) NOT NULL,
    created_at DATE DEFAULT SYSDATE,
    CONSTRAINT fk_accounts_users
        FOREIGN KEY (user_id) REFERENCES USERS(user_id),
    CONSTRAINT fk_accounts_currency
        FOREIGN KEY (currency_code)
        REFERENCES CURRENCIES(currency_code),
    CONSTRAINT chk_account_balance CHECK (balance >= 0)
);

-- 4. TRANSACTIONS
CREATE TABLE TRANSACTIONS (
    transaction_id NUMBER GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    account_id NUMBER NOT NULL,
    transaction_type VARCHAR2(20) NOT NULL,
    amount NUMBER(15,2) NOT NULL,
    transaction_date DATE DEFAULT SYSDATE,
    details VARCHAR2(500),
    CONSTRAINT fk_transactions_account
        FOREIGN KEY (account_id) REFERENCES ACCOUNTS(account_id),
    CONSTRAINT chk_transaction_amount CHECK (amount > 0),
    CONSTRAINT chk_transaction_type CHECK (
        transaction_type IN (
            'DEPOSIT',
            'WITHDRAWAL',
            'TRANSFER_OUT',
            'TRANSFER_IN'
        )
    )
);

-- 5. EXCHANGE RATES
CREATE TABLE EXCHANGERATES (
    rate_id NUMBER GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    from_currency VARCHAR2(3) NOT NULL,
    to_currency VARCHAR2(3) NOT NULL,
    rate NUMBER(10,4) NOT NULL,
    updated_at DATE DEFAULT SYSDATE,
    CONSTRAINT fk_exchange_from
        FOREIGN KEY (from_currency)
        REFERENCES CURRENCIES(currency_code),
    CONSTRAINT fk_exchange_to
        FOREIGN KEY (to_currency)
        REFERENCES CURRENCIES(currency_code),
    CONSTRAINT chk_exchange_rate CHECK (rate > 0),
    CONSTRAINT uq_exchange_pair
        UNIQUE (from_currency, to_currency)
);