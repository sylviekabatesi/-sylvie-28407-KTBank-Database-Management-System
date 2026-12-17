
-- ==========================================
-- KTBank Operations
-- Adapted from Espoir's NovaBank project
-- ==========================================

-- 1. DEPOSIT PROCEDURE

CREATE OR REPLACE PROCEDURE DEPOSIT_MONEY (
    p_account_id IN NUMBER,
    p_amount IN NUMBER
)
AS
BEGIN
    IF p_amount IS NULL OR p_amount <= 0 THEN
        RAISE_APPLICATION_ERROR(-20001, 'Invalid deposit amount.');
    END IF;

    -- Set audit type before updating balance
    AUDIT_CONTEXT_PKG.set_change_type_proc('DEPOSIT');

    UPDATE ACCOUNTS
    SET balance = balance + p_amount
    WHERE account_id = p_account_id;

    IF SQL%ROWCOUNT = 0 THEN
        RAISE_APPLICATION_ERROR(-20002, 'Account not found.');
    END IF;

    INSERT INTO TRANSACTIONS
    (account_id, transaction_type, amount, details)
    VALUES
    (p_account_id, 'DEPOSIT', p_amount, 'Money deposited');

    COMMIT;

EXCEPTION
    WHEN OTHERS THEN
        ROLLBACK;
        RAISE;
END;
/

-- 2. WITHDRAWAL PROCEDURE

CREATE OR REPLACE PROCEDURE WITHDRAW_MONEY (
    p_account_id IN NUMBER,
    p_amount IN NUMBER
)
AS
    v_balance NUMBER;
BEGIN
    IF p_amount IS NULL OR p_amount <= 0 THEN
        RAISE_APPLICATION_ERROR(-20003, 'Invalid withdrawal amount.');
    END IF;

    SELECT balance
    INTO v_balance
    FROM ACCOUNTS
    WHERE account_id = p_account_id
    FOR UPDATE;

    IF v_balance < p_amount THEN
        RAISE_APPLICATION_ERROR(-20004, 'Insufficient funds.');
    END IF;

    -- Set audit type before updating balance
    AUDIT_CONTEXT_PKG.set_change_type_proc('WITHDRAWAL');

    UPDATE ACCOUNTS
    SET balance = balance - p_amount
    WHERE account_id = p_account_id;

    INSERT INTO TRANSACTIONS
    (account_id, transaction_type, amount, details)
    VALUES
    (p_account_id, 'WITHDRAWAL', p_amount, 'Money withdrawn');

    COMMIT;

EXCEPTION
    WHEN OTHERS THEN
        ROLLBACK;
        RAISE;
END;
/

-- 3. TRANSFER PROCEDURE

CREATE OR REPLACE PROCEDURE TRANSFER_MONEY (
    p_from_account IN NUMBER,
    p_to_account IN NUMBER,
    p_amount IN NUMBER
)
AS
    v_balance NUMBER;
    v_from_currency VARCHAR2(3);
    v_to_currency VARCHAR2(3);
    v_rate NUMBER;
    v_received NUMBER;
BEGIN
    IF p_amount IS NULL OR p_amount <= 0 THEN
        RAISE_APPLICATION_ERROR(-20005, 'Invalid transfer amount.');
    END IF;

    IF p_from_account = p_to_account THEN
        RAISE_APPLICATION_ERROR(-20006, 'Cannot transfer to same account.');
    END IF;

    SELECT balance, currency_code
    INTO v_balance, v_from_currency
    FROM ACCOUNTS
    WHERE account_id = p_from_account
    FOR UPDATE;

    SELECT currency_code
    INTO v_to_currency
    FROM ACCOUNTS
    WHERE account_id = p_to_account;

    IF v_balance < p_amount THEN
        RAISE_APPLICATION_ERROR(-20007, 'Insufficient funds.');
    END IF;

    IF v_from_currency = v_to_currency THEN
        v_received := p_amount;
    ELSE
        SELECT rate
        INTO v_rate
        FROM EXCHANGERATES
        WHERE from_currency = v_from_currency
        AND to_currency = v_to_currency;

        v_received := ROUND(p_amount * v_rate, 2);
    END IF;

    -- Audit sender balance change
    AUDIT_CONTEXT_PKG.set_change_type_proc('TRANSFER_OUT');

    UPDATE ACCOUNTS
    SET balance = balance - p_amount
    WHERE account_id = p_from_account;

    -- Audit receiver balance change
    AUDIT_CONTEXT_PKG.set_change_type_proc('TRANSFER_IN');

    UPDATE ACCOUNTS
    SET balance = balance + v_received
    WHERE account_id = p_to_account;

    INSERT INTO TRANSACTIONS
    (account_id, transaction_type, amount, details)
    VALUES
    (p_from_account, 'TRANSFER_OUT', p_amount,
     'Transfer to account ' || p_to_account);

    INSERT INTO TRANSACTIONS
    (account_id, transaction_type, amount, details)
    VALUES
    (p_to_account, 'TRANSFER_IN', v_received,
     'Transfer from account ' || p_from_account);

    COMMIT;

EXCEPTION
    WHEN OTHERS THEN
        ROLLBACK;
        RAISE;
END;
/

-- 4. TRANSACTION HISTORY VIEW

CREATE OR REPLACE VIEW KT_TRANSACTION_HISTORY AS
SELECT
    t.transaction_id,
    u.full_name,
    a.account_id,
    t.transaction_type,
    t.amount,
    a.currency_code,
    t.transaction_date,
    t.details
FROM TRANSACTIONS t
JOIN ACCOUNTS a ON t.account_id = a.account_id
JOIN USERS u ON a.user_id = u.user_id;
