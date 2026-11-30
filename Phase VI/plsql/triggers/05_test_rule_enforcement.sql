/*
Name: Irumva Amani
Student ID: 29765
Group: B
Project: Livestock Production and Productivity Analysis System
Script: 05_test_rule_enforcement.sql
Purpose: Test the weekday/holiday rule. Uses pkg_rule_clock to pretend
         it is a weekday, a weekend or a holiday. All data changes are
         rolled back; audit rows are kept on purpose as evidence.
*/
SET SERVEROUTPUT ON SIZE UNLIMITED
DECLARE
  v_before  NUMBER;
  v_after   NUMBER;
  v_denied  NUMBER;
  v_allowed NUMBER;
  PROCEDURE show(p_test VARCHAR2, p_expected VARCHAR2, p_actual VARCHAR2) IS
  BEGIN
    DBMS_OUTPUT.PUT_LINE(RPAD(p_test,52) || RPAD(p_expected,11) ||
      CASE WHEN INSTR(p_actual, p_expected) > 0 THEN 'PASS  ' ELSE 'FAIL  ' END
      || SUBSTR(p_actual,1,70));
  END;
  FUNCTION logged(p_table VARCHAR2, p_op VARCHAR2, p_res VARCHAR2) RETURN NUMBER IS
    n NUMBER;
  BEGIN
    SELECT COUNT(*) INTO n FROM audit_log
    WHERE  table_name = p_table AND operation = p_op AND result = p_res
    AND    db_user = USER AND action_time > SYSTIMESTAMP - INTERVAL '10' MINUTE;
    RETURN n;
  END;
BEGIN
  DBMS_OUTPUT.PUT_LINE(RPAD('TEST',52) || RPAD('EXPECTED',11) || 'RESULT / ACTUAL');

  -- T01 to T03: Monday 30 Nov 2026 (weekday) denies INSERT, UPDATE and DELETE
  pkg_rule_clock.set_test_date(DATE '2026-11-30');
  BEGIN INSERT INTO farm_units (unit_id, unit_name, location) VALUES ('TR_1','Trigger test','Test');
        show('T01 INSERT on a weekday','ORA-20020','SUCCESS');
  EXCEPTION WHEN OTHERS THEN show('T01 INSERT on a weekday','ORA-20020',SQLERRM); END;
  BEGIN UPDATE farm_units SET location = location WHERE ROWNUM = 1;
        show('T02 UPDATE on a weekday','ORA-20020','SUCCESS');
  EXCEPTION WHEN OTHERS THEN show('T02 UPDATE on a weekday','ORA-20020',SQLERRM); END;
  BEGIN DELETE FROM farm_units WHERE unit_id = 'NO_UNIT';
        show('T03 DELETE on a weekday','ORA-20020','SUCCESS');
  EXCEPTION WHEN OTHERS THEN show('T03 DELETE on a weekday','ORA-20020',SQLERRM); END;

  -- T04: Saturday 5 Dec 2026 (weekend) allows INSERT
  pkg_rule_clock.set_test_date(DATE '2026-12-05');
  BEGIN INSERT INTO farm_units (unit_id, unit_name, location) VALUES ('TR_1','Trigger test','Test');
        show('T04 INSERT on a weekend','SUCCESS','SUCCESS');
  EXCEPTION WHEN OTHERS THEN show('T04 INSERT on a weekend','SUCCESS',SQLERRM); END;
  DELETE FROM farm_units WHERE unit_id = 'TR_1';   -- remove the test unit (weekend, allowed)

  -- T05: Friday 25 Dec 2026 (holiday) denies INSERT
  pkg_rule_clock.set_test_date(DATE '2026-12-25');
  BEGIN INSERT INTO farm_units (unit_id, unit_name, location) VALUES ('TR_2','Trigger test','Test');
        show('T05 INSERT on a holiday','ORA-20021','SUCCESS');
  EXCEPTION WHEN OTHERS THEN show('T05 INSERT on a holiday','ORA-20021',SQLERRM); END;

  -- T06: the compound trigger writes ONE audit row for a 50-row change
  pkg_rule_clock.set_test_date(DATE '2026-12-05');
  SELECT COUNT(*) INTO v_before FROM audit_log WHERE table_name = 'PRODUCTION_LOG';
  UPDATE production_log SET milk_yield = milk_yield WHERE ROWNUM <= 50;
  SELECT COUNT(*) INTO v_after FROM audit_log WHERE table_name = 'PRODUCTION_LOG';
  show('T06 50-row UPDATE logs ONE audit row','logs+1','logs+' || (v_after - v_before));

  -- T07: every attempt, allowed or denied, is in the audit log with the user's name
  v_denied  := logged('FARM_UNITS','INSERT','DENIED');
  v_allowed := logged('FARM_UNITS','INSERT','ALLOWED');
  show('T07a denied attempts logged with user name',  'OK', CASE WHEN v_denied  >= 1 THEN 'OK count=' || v_denied  ELSE 'none' END);
  show('T07b allowed attempts logged with user name', 'OK', CASE WHEN v_allowed >= 1 THEN 'OK count=' || v_allowed ELSE 'none' END);

  pkg_rule_clock.clear_test_date;
  ROLLBACK;
  DBMS_OUTPUT.PUT_LINE('Test data rolled back. Audit rows are kept.');
END;
/
