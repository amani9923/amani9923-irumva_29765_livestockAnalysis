/*
Name: Irumva Amani
Student ID: 29765
Group: B
Project: Livestock Production and Productivity Analysis System
Script: 03_proc_log_audit.sql
Purpose: Write one row to AUDIT_LOG. It is an AUTONOMOUS TRANSACTION, so
         the log row is saved even when the calling statement is rolled
         back (denied attempts must still be recorded).
*/
CREATE OR REPLACE PROCEDURE proc_log_audit (
  p_table     IN audit_log.table_name%TYPE,
  p_operation IN audit_log.operation%TYPE,
  p_result    IN audit_log.result%TYPE,
  p_reason    IN audit_log.reason%TYPE DEFAULT NULL
) AS
  PRAGMA AUTONOMOUS_TRANSACTION;
BEGIN
  INSERT INTO audit_log (table_name, operation, result, reason)
  VALUES (UPPER(p_table), UPPER(p_operation), UPPER(p_result), SUBSTR(p_reason, 1, 200));
  COMMIT;   -- commits only this log row, never the caller's work
EXCEPTION
  WHEN OTHERS THEN
    ROLLBACK;
    IF SQLCODE IN (-2290, -1400) THEN
      RAISE_APPLICATION_ERROR(-20010,
        'Audit entry rejected: table is required, operation must be INSERT, '
        || 'UPDATE or DELETE, and result must be ALLOWED or DENIED.');
    ELSE
      RAISE_APPLICATION_ERROR(-20009, 'Unexpected error: ' || SQLERRM);
    END IF;
END proc_log_audit;
/
SHOW ERRORS



Test


SET SERVEROUTPUT ON SIZE UNLIMITED
DECLARE
  v_txt VARCHAR2(200);
  v_a   NUMBER;
  v_b   NUMBER;
  PROCEDURE show(p_test VARCHAR2, p_expected VARCHAR2, p_actual VARCHAR2) IS
  BEGIN
    DBMS_OUTPUT.PUT_LINE(RPAD(p_test,46) || RPAD(p_expected,14) ||
      CASE WHEN INSTR(p_actual, p_expected) > 0 THEN 'PASS  ' ELSE 'FAIL  ' END
      || SUBSTR(p_actual,1,60));
  END;
BEGIN
  DBMS_OUTPUT.PUT_LINE(RPAD('TEST',46) || RPAD('EXPECTED',14) || 'RESULT / ACTUAL');

  proc_log_audit('farm_units', 'insert', 'allowed', 'TEST allowed');
  SELECT table_name || '/' || operation || '/' || result || '/' || db_user
  INTO   v_txt FROM audit_log WHERE reason = 'TEST allowed';
  show('T01 allowed entry, text normalised, user saved', 'FARM_UNITS/INSERT/ALLOWED/IRUMVA_ADMIN', v_txt);

  proc_log_audit('FARM_UNITS', 'DELETE', 'DENIED', 'TEST denied');
  SELECT table_name || '/' || operation || '/' || result || '/' || db_user
  INTO   v_txt FROM audit_log WHERE reason = 'TEST denied';
  show('T02 denied entry saved', 'FARM_UNITS/DELETE/DENIED/IRUMVA_ADMIN', v_txt);

  -- T03: the key proof. The main change is rolled back, the log row survives.
  INSERT INTO farm_units (unit_id, unit_name, location) VALUES ('AU_T', 'Audit test', 'Test');
  proc_log_audit('FARM_UNITS', 'INSERT', 'DENIED', 'TEST outer rolled back');
  ROLLBACK;
  SELECT COUNT(*) INTO v_a FROM farm_units WHERE unit_id = 'AU_T';
  SELECT COUNT(*) INTO v_b FROM audit_log  WHERE reason = 'TEST outer rolled back';
  show('T03 ROLLBACK PROOF: change gone, log kept', 'units=0 logs=1', 'units=' || v_a || ' logs=' || v_b);

  BEGIN proc_log_audit('FARM_UNITS', 'SELECT', 'DENIED', 'TEST bad operation');
        show('T04 invalid operation (invalid)', 'ORA-20010', 'SUCCESS');
  EXCEPTION WHEN OTHERS THEN show('T04 invalid operation (invalid)', 'ORA-20010', SQLERRM); END;

  BEGIN proc_log_audit('FARM_UNITS', 'INSERT', 'MAYBE', 'TEST bad result');
        show('T05 invalid result (invalid)', 'ORA-20010', 'SUCCESS');
  EXCEPTION WHEN OTHERS THEN show('T05 invalid result (invalid)', 'ORA-20010', SQLERRM); END;

  BEGIN proc_log_audit(NULL, 'INSERT', 'DENIED', 'TEST null table');
        show('T06 NULL table (invalid)', 'ORA-20010', 'SUCCESS');
  EXCEPTION WHEN OTHERS THEN show('T06 NULL table (invalid)', 'ORA-20010', SQLERRM); END;

  proc_log_audit('FARM_UNITS', 'UPDATE', 'DENIED', 'TEST long ' || RPAD('x', 291, 'x'));
  SELECT LENGTH(reason) INTO v_a FROM audit_log WHERE reason LIKE 'TEST long%';
  show('T07 reason of 300 characters cut to 200 (edge)', 'length=200', 'length=' || v_a);

  -- clean up only the rows created by this test
  DELETE FROM audit_log WHERE reason LIKE 'TEST%';
  COMMIT;
  SELECT COUNT(*) INTO v_a FROM audit_log WHERE reason LIKE 'TEST%';
  DBMS_OUTPUT.PUT_LINE('Test rows left in audit_log: ' || v_a);
END;
/
