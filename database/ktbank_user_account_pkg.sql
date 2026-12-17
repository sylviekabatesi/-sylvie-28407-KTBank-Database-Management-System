-- KTBank User and Account Package
-- Adapted from Espoir's NovaBank project

CREATE OR REPLACE PACKAGE USER_ACCOUNT_PKG AS

    FUNCTION CREATE_USER_WITH_ACCOUNT_FN(
        p_full_name IN VARCHAR2,
        p_email IN VARCHAR2,
        p_phone IN VARCHAR2,
        p_currency_code IN VARCHAR2
    ) RETURN VARCHAR2;

    PROCEDURE CREATE_USER_WITH_ACCOUNT_PROC(
        p_full_name IN VARCHAR2,
        p_email IN VARCHAR2,
        p_phone IN VARCHAR2,
        p_currency_code IN VARCHAR2
    );

END USER_ACCOUNT_PKG;
/

CREATE OR REPLACE PACKAGE BODY USER_ACCOUNT_PKG AS

    FUNCTION CREATE_USER_WITH_ACCOUNT_FN(
        p_full_name IN VARCHAR2,
        p_email IN VARCHAR2,
        p_phone IN VARCHAR2,
        p_currency_code IN VARCHAR2
    ) RETURN VARCHAR2 IS

        v_user_id NUMBER;
        v_account_id NUMBER;

    BEGIN
        IF p_full_name IS NULL OR p_email IS NULL
           OR p_currency_code IS NULL THEN
            RAISE_APPLICATION_ERROR(
                -20001,
                'Name, email and currency are required.'
            );
        END IF;

        INSERT INTO USERS (full_name, email, phone)
        VALUES (p_full_name, p_email, p_phone)
        RETURNING user_id INTO v_user_id;

        INSERT INTO ACCOUNTS (user_id, balance, currency_code)
        VALUES (v_user_id, 0, UPPER(p_currency_code))
        RETURNING account_id INTO v_account_id;

        RETURN 'User created. User ID: ' || v_user_id ||
               ', Account ID: ' || v_account_id;

    END CREATE_USER_WITH_ACCOUNT_FN;


    PROCEDURE CREATE_USER_WITH_ACCOUNT_PROC(
        p_full_name IN VARCHAR2,
        p_email IN VARCHAR2,
        p_phone IN VARCHAR2,
        p_currency_code IN VARCHAR2
    ) IS

        v_message VARCHAR2(400);

    BEGIN
        v_message := CREATE_USER_WITH_ACCOUNT_FN(
            p_full_name,
            p_email,
            p_phone,
            p_currency_code
        );

        DBMS_OUTPUT.PUT_LINE(v_message);
        COMMIT;

    EXCEPTION
        WHEN OTHERS THEN
            ROLLBACK;
            RAISE;
    END CREATE_USER_WITH_ACCOUNT_PROC;

END USER_ACCOUNT_PKG;
/