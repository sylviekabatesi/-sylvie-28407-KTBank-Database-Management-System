-- KTBank User Profile Procedure
-- Adapted from Espoir's NovaBank project

CREATE OR REPLACE PROCEDURE SHOW_USER_PROFILE (
    p_user_id IN NUMBER
)
IS
    v_name USERS.full_name%TYPE;
    v_email USERS.email%TYPE;
    v_phone USERS.phone%TYPE;
BEGIN
    SELECT full_name, email, phone
    INTO v_name, v_email, v_phone
    FROM USERS
    WHERE user_id = p_user_id;

    DBMS_OUTPUT.PUT_LINE('========== KTBANK USER PROFILE ==========');
    DBMS_OUTPUT.PUT_LINE('User ID: ' || p_user_id);
    DBMS_OUTPUT.PUT_LINE('Name: ' || v_name);
    DBMS_OUTPUT.PUT_LINE('Email: ' || v_email);
    DBMS_OUTPUT.PUT_LINE('Phone: ' || v_phone);

    DBMS_OUTPUT.PUT_LINE('========== ACCOUNTS ==========');

    FOR acc IN (
        SELECT account_id, balance, currency_code
        FROM ACCOUNTS
        WHERE user_id = p_user_id
    )
    LOOP
        DBMS_OUTPUT.PUT_LINE(
            'Account ID: ' || acc.account_id ||
            ' | Balance: ' || acc.balance ||
            ' | Currency: ' || acc.currency_code
        );
    END LOOP;

    DBMS_OUTPUT.PUT_LINE('========== TRANSACTION HISTORY ==========');

    FOR trans IN (
        SELECT t.transaction_id,
               t.transaction_type,
               t.amount,
               t.transaction_date,
               a.currency_code
        FROM TRANSACTIONS t
        JOIN ACCOUNTS a ON t.account_id = a.account_id
        WHERE a.user_id = p_user_id
        ORDER BY t.transaction_date DESC
    )
    LOOP
        DBMS_OUTPUT.PUT_LINE(
            'Transaction ID: ' || trans.transaction_id ||
            ' | Type: ' || trans.transaction_type ||
            ' | Amount: ' || trans.amount ||
            ' | Currency: ' || trans.currency_code ||
            ' | Date: ' || TO_CHAR(trans.transaction_date, 'DD-MON-YYYY')
        );
    END LOOP;

EXCEPTION
    WHEN NO_DATA_FOUND THEN
        DBMS_OUTPUT.PUT_LINE('User not found.');
END;
/