
Name: Irumva Amani

Project: Livestock Production & productivity Analysis System
Script: proc_log_daily_yield.
Purpose: Record one animal's milk yield for a day, rejecting
         out-of-range yields, unknown animals and duplicates.

CREATE OR REPLACE PROCEDURE proc_log_daily_yield (
  p_tag_id     IN livestock_registry.tag_id%TYPE,
  p_log_date   IN production_log.log_date%TYPE,
  p_milk_yield IN production_log.milk_yield%TYPE
) AS
  v_count NUMBER;
BEGIN
  -- Rule 1: the yield must be inside the allowed range
  IF p_milk_yield IS NULL
     OR p_milk_yield < pkg_livestock_mgmt.c_min_yield
     OR p_milk_yield > pkg_livestock_mgmt.c_max_yield THEN
    RAISE pkg_livestock_mgmt.e_invalid_yield;
  END IF;

  -- Rule 2: the animal must exist
  SELECT COUNT(*) INTO v_count
  FROM   livestock_registry
  WHERE  tag_id = p_tag_id;
  IF v_count = 0 THEN
    RAISE NO_DATA_FOUND;
  END IF;

  -- No COMMIT here: the calling program decides (Design Question 5)
  INSERT INTO production_log (tag_id, log_date, milk_yield)
  VALUES (p_tag_id, p_log_date, p_milk_yield);

EXCEPTION
  WHEN pkg_livestock_mgmt.e_invalid_yield THEN
    RAISE_APPLICATION_ERROR(pkg_livestock_mgmt.c_err_invalid_yield,
      'Yield must be between ' || pkg_livestock_mgmt.c_min_yield || ' and '
      || pkg_livestock_mgmt.c_max_yield || ' litres.');
  WHEN NO_DATA_FOUND THEN
    RAISE_APPLICATION_ERROR(pkg_livestock_mgmt.c_err_not_found,
      'Animal ' || p_tag_id || ' was not found.');
  WHEN DUP_VAL_ON_INDEX THEN
    RAISE_APPLICATION_ERROR(pkg_livestock_mgmt.c_err_duplicate,
      'A yield is already recorded for this animal on this date.');
  WHEN OTHERS THEN
    IF SQLCODE = -2290 THEN
      RAISE_APPLICATION_ERROR(pkg_livestock_mgmt.c_err_invalid_yield,
        'Yield must be a positive number.');
    ELSE
      RAISE_APPLICATION_ERROR(pkg_livestock_mgmt.c_err_other,
        'Unexpected error: ' || SQLERRM);











         test





         SET SERVEROUTPUT ON SIZE UNLIMITED
DECLARE
  v_tag livestock_registry.tag_id%TYPE;
  PROCEDURE show(p_test VARCHAR2, p_expected VARCHAR2, p_actual VARCHAR2) IS
  BEGIN
    DBMS_OUTPUT.PUT_LINE(RPAD(p_test,34) || RPAD(p_expected,11) ||
      CASE WHEN INSTR(p_actual, p_expected) > 0 THEN 'PASS  ' ELSE 'FAIL  ' END
      || SUBSTR(p_actual,1,70));
  END;
BEGIN
  SELECT MIN(tag_id) INTO v_tag FROM livestock_registry;
  DBMS_OUTPUT.PUT_LINE(RPAD('TEST',34) || RPAD('EXPECTED',11) || 'RESULT / ACTUAL');

  BEGIN proc_log_daily_yield(v_tag, DATE '2030-01-01', 25.5);
        show('T01 yield 25.5 (normal)','SUCCESS','SUCCESS');
  EXCEPTION WHEN OTHERS THEN show('T01 yield 25.5 (normal)','SUCCESS',SQLERRM); END;

  BEGIN proc_log_daily_yield(v_tag, DATE '2030-01-02', 0);
        show('T02 yield 0 (edge)','SUCCESS','SUCCESS');
  EXCEPTION WHEN OTHERS THEN show('T02 yield 0 (edge)','SUCCESS',SQLERRM); END;

  BEGIN proc_log_daily_yield(v_tag, DATE '2030-01-03', 100);
        show('T03 yield 100 (edge)','SUCCESS','SUCCESS');
  EXCEPTION WHEN OTHERS THEN show('T03 yield 100 (edge)','SUCCESS',SQLERRM); END;

  BEGIN proc_log_daily_yield(v_tag, DATE '2030-01-04', 101);
        show('T04 yield 101 (edge)','ORA-20001','SUCCESS');
  EXCEPTION WHEN OTHERS THEN show('T04 yield 101 (edge)','ORA-20001',SQLERRM); END;

  BEGIN proc_log_daily_yield(v_tag, DATE '2030-01-05', -5);
        show('T05 yield -5 (invalid)','ORA-20001','SUCCESS');
  EXCEPTION WHEN OTHERS THEN show('T05 yield -5 (invalid)','ORA-20001',SQLERRM); END;

  BEGIN proc_log_daily_yield('GHOST_COW', DATE '2030-01-06', 10);
        show('T06 unknown animal (invalid)','ORA-20002','SUCCESS');
  EXCEPTION WHEN OTHERS THEN show('T06 unknown animal (invalid)','ORA-20002',SQLERRM); END;

  BEGIN proc_log_daily_yield(v_tag, DATE '2030-01-01', 12);
        show('T07 same cow and date (invalid)','ORA-20003','SUCCESS');
  EXCEPTION WHEN OTHERS THEN show('T07 same cow and date (invalid)','ORA-20003',SQLERRM); END;

  ROLLBACK;
  DBMS_OUTPUT.PUT_LINE('All test data rolled back.');
END;
/








         Then confirm nothing was left behind

SELECT COUNT(*) AS leftover FROM production_log WHERE log_date >= DATE '2030-01-01';




         
    END IF;
END proc_log_daily_yield;
/
SHOW ERRORS
