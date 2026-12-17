
-- KTBank Audit System
-- Adapted from Espoir's NovaBank project

-- 1. Audit table
CREATE TABLE ACCOUNTS_LOG (
    log_id NUMBER GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    account_id NUMBER NOT NULL,
    old_balance NUMBER(15,2),
    new_balance NUMBER(15,2),
    change_type VARCHAR2(30),
    changed_at TIMESTAMP DEFAULT SYSTIMESTAMP
);

-- 2. Package for setting audit operation type
CREATE OR REPLACE PACKAGE AUDIT_CONTEXT_PKG AS
    PROCEDURE set_change_type_proc(p_type IN VARCHAR2);
END AUDIT_CONTEXT_PKG;
/

CREATE OR REPLACE PACKAGE BODY AUDIT_CONTEXT_PKG AS
    PROCEDURE set_change_type_proc(p_type IN VARCHAR2) IS
    BEGIN
        DBMS_SESSION.SET_CONTEXT(
            'PEERFLOW_CTX',
            'CHANGE_TYPE',
            p_type
        );
    END set_change_type_proc;
END AUDIT_CONTEXT_PKG;
/

-- 3. Create application context
CREATE CONTEXT PEERFLOW_CTX
USING AUDIT_CONTEXT_PKG;

-- 4. Trigger for account balance changes
CREATE OR REPLACE TRIGGER TRG_LOG_ACCOUNT_CHANGES
AFTER UPDATE OF balance ON ACCOUNTS
FOR EACH ROW
BEGIN
    INSERT INTO ACCOUNTS_LOG (
        account_id,
        old_balance,
        new_balance,
        change_type,
        changed_at
    )
    VALUES (
        :OLD.account_id,
        :OLD.balance,
        :NEW.balance,
        SYS_CONTEXT('PEERFLOW_CTX', 'CHANGE_TYPE'),
        SYSTIMESTAMP
    );
END;
/
