/*
Name: Irumva Amani
Student ID: 29765
Group: B
Project: Livestock Production and Productivity Analysis System
Script: 01_fn_get_feed_efficiency.sql
Purpose: Litres of milk produced per kg of feed for one farm unit.
         Rounded to 3 decimals.
*/
CREATE OR REPLACE FUNCTION fn_get_feed_efficiency (
  p_unit_id IN farm_units.unit_id%TYPE
) RETURN NUMBER AS
  v_unit farm_units.unit_id%TYPE;
  v_milk NUMBER;
  v_feed NUMBER;
BEGIN
  -- Rule 1: the farm unit must exist (raises NO_DATA_FOUND if not)
  SELECT unit_id INTO v_unit
  FROM   farm_units
  WHERE  unit_id = p_unit_id;

  -- Total milk produced by the animals in this unit
  SELECT NVL(SUM(p.milk_yield), 0) INTO v_milk
  FROM   production_log p
  JOIN   livestock_registry r ON p.tag_id = r.tag_id
  WHERE  r.unit_id = p_unit_id;

  -- Total feed given to this unit
  SELECT NVL(SUM(amount_kg), 0) INTO v_feed
  FROM   feed_consumption
  WHERE  unit_id = p_unit_id;

  -- Rule 2: no feed means the ratio cannot be calculated
  IF v_feed = 0 THEN
    RAISE ZERO_DIVIDE;
  END IF;

  RETURN ROUND(v_milk / v_feed, 3);

EXCEPTION
  WHEN NO_DATA_FOUND THEN
    RAISE_APPLICATION_ERROR(pkg_livestock_mgmt.c_err_unit_missing,
      'Farm unit ' || p_unit_id || ' was not found.');
  WHEN ZERO_DIVIDE THEN
    RAISE_APPLICATION_ERROR(pkg_livestock_mgmt.c_err_invalid_input,
      'Farm unit ' || p_unit_id || ' has no feed records.');
  WHEN OTHERS THEN
    RAISE_APPLICATION_ERROR(pkg_livestock_mgmt.c_err_other,
      'Unexpected error: ' || SQLERRM);
END fn_get_feed_efficiency;
/
SHOW ERRORS









test

SET SERVEROUTPUT ON SIZE UNLIMITED
DECLARE
  v_breed breed.breed_id%TYPE;
  v_real  farm_units.unit_id%TYPE;
  v_res   NUMBER;
  PROCEDURE show(p_test VARCHAR2, p_expected VARCHAR2, p_actual VARCHAR2) IS
  BEGIN
    DBMS_OUTPUT.PUT_LINE(RPAD(p_test,38) || RPAD(p_expected,11) ||
      CASE WHEN INSTR(p_actual, p_expected) > 0 THEN 'PASS  ' ELSE 'FAIL  ' END
      || SUBSTR(p_actual,1,70));
  END;
BEGIN
  SELECT MIN(breed_id) INTO v_breed FROM breed;

  -- FE_A: 30 litres of milk, 10 kg of feed  -> 3
  INSERT INTO farm_units (unit_id, unit_name, location) VALUES ('FE_A','Test A','Test');
  INSERT INTO livestock_registry (tag_id, breed_id, unit_id, birth_date, gender)
    VALUES ('FE_A_1', v_breed, 'FE_A', ADD_MONTHS(TRUNC(SYSDATE), -24), 'Female');
  INSERT INTO production_log (tag_id, log_date, milk_yield) VALUES ('FE_A_1', DATE '2030-01-01', 20);
  INSERT INTO production_log (tag_id, log_date, milk_yield) VALUES ('FE_A_1', DATE '2030-01-02', 10);
  INSERT INTO feed_consumption (unit_id, feed_date, feed_type, amount_kg) VALUES ('FE_A', DATE '2030-01-01', 'Hay', 10);

  -- FE_B: feed but no milk -> 0
  INSERT INTO farm_units (unit_id, unit_name, location) VALUES ('FE_B','Test B','Test');
  INSERT INTO feed_consumption (unit_id, feed_date, feed_type, amount_kg) VALUES ('FE_B', DATE '2030-01-01', 'Hay', 10);

  -- FE_C: no feed at all -> error
  INSERT INTO farm_units (unit_id, unit_name, location) VALUES ('FE_C','Test C','Test');

  SELECT MIN(f.unit_id) INTO v_real FROM feed_consumption f
  WHERE  f.unit_id NOT LIKE 'FE\_%' ESCAPE '\'
  AND    EXISTS (SELECT 1 FROM livestock_registry r JOIN production_log p ON p.tag_id = r.tag_id
                 WHERE r.unit_id = f.unit_id);

  DBMS_OUTPUT.PUT_LINE(RPAD('TEST',38) || RPAD('EXPECTED',11) || 'RESULT / ACTUAL');

  BEGIN v_res := fn_get_feed_efficiency('FE_A');
        show('T01 30 L / 10 kg = 3 (normal)','value=3 ','SUCCESS value=' || v_res || ' ');
  EXCEPTION WHEN OTHERS THEN show('T01 30 L / 10 kg = 3 (normal)','value=3 ',SQLERRM); END;

  BEGIN v_res := fn_get_feed_efficiency(v_real);
        show('T02 real farm unit (normal)','SUCCESS','SUCCESS unit=' || v_real || ' value=' || v_res);
  EXCEPTION WHEN OTHERS THEN show('T02 real farm unit (normal)','SUCCESS',SQLERRM); END;

  BEGIN v_res := fn_get_feed_efficiency('FE_B');
        show('T03 feed but no milk (edge)','value=0 ','SUCCESS value=' || v_res || ' ');
  EXCEPTION WHEN OTHERS THEN show('T03 feed but no milk (edge)','value=0 ',SQLERRM); END;

  BEGIN v_res := fn_get_feed_efficiency('FE_C');
        show('T04 no feed records (invalid)','ORA-20006','SUCCESS');
  EXCEPTION WHEN OTHERS THEN show('T04 no feed records (invalid)','ORA-20006',SQLERRM); END;

  BEGIN v_res := fn_get_feed_efficiency('NO_UNIT');
        show('T05 unknown unit (invalid)','ORA-20004','SUCCESS');
  EXCEPTION WHEN OTHERS THEN show('T05 unknown unit (invalid)','ORA-20004',SQLERRM); END;

  BEGIN v_res := fn_get_feed_efficiency(NULL);
        show('T06 NULL unit (invalid)','ORA-20004','SUCCESS');
  EXCEPTION WHEN OTHERS THEN show('T06 NULL unit (invalid)','ORA-20004',SQLERRM); END;

  ROLLBACK;
  DBMS_OUTPUT.PUT_LINE('All test data rolled back.');
END;
/

---Then confirm nothing was left behind
SELECT COUNT(*) AS leftover_units FROM farm_units WHERE unit_id LIKE 'FE\_%' ESCAPE '\';
SELECT COUNT(*) AS leftover_logs  FROM production_log WHERE log_date >= DATE '2030-01-01';
