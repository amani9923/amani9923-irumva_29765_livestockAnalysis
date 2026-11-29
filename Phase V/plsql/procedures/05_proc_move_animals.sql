/*
Name: Irumva Amani
Student ID: 29765
Group: B
Project: Livestock Production and Productivity Analysis System
Script: 05_proc_move_animals.sql
Purpose: Move all animals from one farm unit to another as one unit
         of work. Returns how many moved (OUT). If any rule fails
         after the update, everything is rolled back to the savepoint.

CREATE OR REPLACE PROCEDURE proc_move_animals (
  p_from_unit IN  farm_units.unit_id%TYPE,
  p_to_unit   IN  farm_units.unit_id%TYPE,
  p_moved     OUT NUMBER
) AS
  v_count NUMBER;
BEGIN
  SAVEPOINT sp_move_animals;
  p_moved := 0;

  -- Rule 1: both units must exist and be different
  SELECT COUNT(*) INTO v_count
  FROM   farm_units
  WHERE  unit_id IN (p_from_unit, p_to_unit);
  IF v_count < 2 OR p_from_unit = p_to_unit THEN
    RAISE_APPLICATION_ERROR(pkg_livestock_mgmt.c_err_unit_missing,
      'Both farm units must exist and be different.');
  END IF;

  -- Step 1: move the animals
  UPDATE livestock_registry
  SET    unit_id = p_to_unit
  WHERE  unit_id = p_from_unit;
  p_moved := SQL%ROWCOUNT;

  -- Rule 2 (checked after the move): the target unit must not be over capacity
  SELECT COUNT(*) INTO v_count
  FROM   livestock_registry
  WHERE  unit_id = p_to_unit;
  IF v_count > pkg_livestock_mgmt.c_max_unit_animals THEN
    RAISE_APPLICATION_ERROR(pkg_livestock_mgmt.c_err_capacity,
      'Farm unit ' || p_to_unit || ' cannot hold more than '
      || pkg_livestock_mgmt.c_max_unit_animals || ' animals.');
  END IF;
  -- No COMMIT here: the calling program decides (Design Question 5)

EXCEPTION
  WHEN OTHERS THEN
    ROLLBACK TO sp_move_animals;   -- undo the update, keep earlier work
    p_moved := 0;
    IF SQLCODE BETWEEN -20999 AND -20000 THEN
      RAISE;                       -- already one of our clear messages
    ELSE
      RAISE_APPLICATION_ERROR(pkg_livestock_mgmt.c_err_other,
        'Unexpected error: ' || SQLERRM);





Test






SET SERVEROUTPUT ON SIZE UNLIMITED
DECLARE
  v_breed breed.breed_id%TYPE;
  v_moved NUMBER;
  PROCEDURE show(p_test VARCHAR2, p_expected VARCHAR2, p_actual VARCHAR2) IS
  BEGIN
    DBMS_OUTPUT.PUT_LINE(RPAD(p_test,40) || RPAD(p_expected,14) ||
      CASE WHEN INSTR(p_actual, p_expected) > 0 THEN 'PASS  ' ELSE 'FAIL  ' END
      || SUBSTR(p_actual,1,60));
  END;
  FUNCTION cnt(p_unit VARCHAR2) RETURN NUMBER IS
    v NUMBER;
  BEGIN
    SELECT COUNT(*) INTO v FROM livestock_registry WHERE unit_id = p_unit;
    RETURN v;
  END;
  PROCEDURE make_unit(p_unit VARCHAR2, p_animals NUMBER) IS
  BEGIN
    INSERT INTO farm_units (unit_id, unit_name, location) VALUES (p_unit, 'Test unit', 'Test');
    FOR i IN 1 .. p_animals LOOP
      INSERT INTO livestock_registry (tag_id, breed_id, unit_id, birth_date, gender)
      VALUES (p_unit || '_' || i, v_breed, p_unit, ADD_MONTHS(TRUNC(SYSDATE), -24), 'Female');
    END LOOP;
  END;
BEGIN
  SELECT MIN(breed_id) INTO v_breed FROM breed;
  make_unit('MV_A', 3);   make_unit('MV_B', 0);
  make_unit('MV_C', 20);  make_unit('MV_D', 0);
  make_unit('MV_E', 21);  make_unit('MV_F', 0);
  make_unit('MV_G', 0);   make_unit('MV_H', 0);
  DBMS_OUTPUT.PUT_LINE(RPAD('TEST',40) || RPAD('EXPECTED',14) || 'RESULT / ACTUAL');

  BEGIN proc_move_animals('MV_A','MV_B',v_moved);
        show('T01 move 3 animals (normal)','moved=3','SUCCESS moved=' || v_moved || ' src=' || cnt('MV_A') || ' dst=' || cnt('MV_B'));
  EXCEPTION WHEN OTHERS THEN show('T01 move 3 animals (normal)','moved=3',SQLERRM); END;

  BEGIN proc_move_animals('MV_C','MV_D',v_moved);
        show('T02 move exactly 20 (edge)','moved=20','SUCCESS moved=' || v_moved);
  EXCEPTION WHEN OTHERS THEN show('T02 move exactly 20 (edge)','moved=20',SQLERRM); END;

  BEGIN proc_move_animals('MV_G','MV_H',v_moved);
        show('T03 empty source unit (edge)','moved=0','SUCCESS moved=' || v_moved);
  EXCEPTION WHEN OTHERS THEN show('T03 empty source unit (edge)','moved=0',SQLERRM); END;

  BEGIN proc_move_animals('MV_E','MV_F',v_moved);
        show('T04 move 21, over capacity (invalid)','ORA-20008','SUCCESS');
  EXCEPTION WHEN OTHERS THEN show('T04 move 21, over capacity (invalid)','ORA-20008',SQLERRM); END;

  show('T05 ROLLBACK PROOF: data unchanged','src=21 dst=0','src=' || cnt('MV_E') || ' dst=' || cnt('MV_F'));

  BEGIN proc_move_animals('MV_A','NO_UNIT',v_moved);
        show('T06 unknown target unit (invalid)','ORA-20004','SUCCESS');
  EXCEPTION WHEN OTHERS THEN show('T06 unknown target unit (invalid)','ORA-20004',SQLERRM); END;

  BEGIN proc_move_animals('MV_A','MV_A',v_moved);
        show('T07 same unit (invalid)','ORA-20004','SUCCESS');
  EXCEPTION WHEN OTHERS THEN show('T07 same unit (invalid)','ORA-20004',SQLERRM); END;

  ROLLBACK;
  DBMS_OUTPUT.PUT_LINE('All test data rolled back.');
END;
/


Then check that nothing was left behind




SELECT COUNT(*) AS leftover_units FROM farm_units WHERE unit_id LIKE 'MV\_%' ESCAPE '\';
SELECT COUNT(*) AS animals FROM livestock_registry;
    END IF;
END proc_move_animals;
/
SHOW ERRORS
