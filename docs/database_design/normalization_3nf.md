
# KTBank Database Normalization to Third Normal Form (3NF)

## 1. Introduction

Database normalization is the process of organizing data into related tables to reduce duplication, prevent data anomalies, and improve data integrity.

KTBank uses five main relational tables:

1. USERS
2. ACCOUNTS
3. TRANSACTIONS
4. CURRENCIES
5. EXCHANGERATES

## 2. First Normal Form (1NF)

A table satisfies 1NF when:
- Each column contains a single atomic value.
- Each record can be uniquely identified.
- There are no repeating groups or multiple values in one field.

Application in KTBank:

Each user, account, transaction, currency, and exchange-rate record is stored separately. Primary keys uniquely identify records.

## 3. Second Normal Form (2NF)

A table satisfies 2NF when:
- It already satisfies 1NF.
- Every non-key attribute depends on the whole primary key.
- There are no partial dependencies on part of a composite key.

Application in KTBank:

The main KTBank tables use single-column primary keys. Their non-key attributes are associated with their respective record identifiers. The exchange-rate table also has a unique constraint on the currency pair.

## 4. Third Normal Form (3NF)

A table satisfies 3NF when:
- It already satisfies 2NF.
- Non-key attributes depend on the key, the whole key, and nothing but the key.
- There are no inappropriate transitive dependencies between non-key attributes.

Application in KTBank:

### USERS
Stores user details such as full name, email, phone, and creation date.

### ACCOUNTS
Stores account information and links each account to its owner through user_id. Currency information is referenced through currency_code.

### TRANSACTIONS
Stores transaction details and links each transaction to an account through account_id.

### CURRENCIES
Stores each currency's code, name, and symbol separately.

### EXCHANGERATES
Stores exchange rates between currency pairs and references the CURRENCIES table.

## 5. Benefits of Normalization in KTBank

- Reduces unnecessary duplication of user and currency information.
- Improves consistency of account and transaction records.
- Supports referential integrity through foreign keys.
- Makes database maintenance easier.
- Helps prevent insertion, update, and deletion anomalies.

## 6. Conclusion

The KTBank database separates users, accounts, transactions, currencies, and exchange rates into related tables. This design supports normalization and data integrity.

The final 3NF status must be confirmed by reviewing all functional dependencies and the actual database constraints.
