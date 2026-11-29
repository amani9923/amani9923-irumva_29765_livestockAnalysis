
Name: Irumva Amani

Project: Livestock Production and Productivity Analysis System
Script: 04_proc_register_animal.sql
Purpose: Register a new animal. The tag is cleaned (trimmed, uppercase)
         and returned to the caller through an IN OUT parame


CREATE OR REPLACE PROCEDURE proc_register_animal (
  p_tag_id     IN OUT livestock_registry.tag_id%TYPE,
  p_breed_name IN     breed.breed_name%TYPE,
  p_unit_id    IN     livestock_registry.unit_id%TYPE,
  p_age_months IN     NUMBER,
  p_gender     IN     livestock_registry.gender%TYPE DEFAULT 'Female'
) AS
  v_breed_id breed.breed_id%TYPE;
BEGIN
  -- Standardise the tag so 'cow 01 ' and 'COW 01' are the same animal
  p_tag_id := UPPER(TRIM(p_tag_id));

  -- Rule 1: tag is required and age cannot be negative
  IF p_tag_id IS NULL OR p_age_months IS NULL OR p_age_months < 0 THEN
    RAISE_APPLICATION_ERROR(pkg_livestock_mgmt.c_err_invalid_input,
      'Tag is required and age cannot be negative.');
  END IF;

  -- Rule 2: the breed must exist (raises NO_DATA_FOUND if not)
  SELECT breed_id INTO v_breed_id
  FROM   breed
  WHERE  breed_name = p_breed_name;

  -- The primary key rejects a duplicate tag; the foreign key rejects an
  -- unknown farm unit. No COMMIT here (Design Question 5).
  INSERT INTO livestock_registry (tag_id, breed_id, unit_id, birth_date, gender)
  VALUES (p_tag_id, v_breed_id, p_unit_id,
          ADD_MONTHS(TRUNC(SYSDATE), -p_age_months), p_gender);

EXCEPTION
  WHEN NO_DATA_FOUND THEN
    RAISE_APPLICATION_ERROR(pkg_livestock_mgmt.c_err_not_found,
      'Breed ' || p_breed_name || ' was not found.');
  WHEN DUP_VAL_ON_INDEX THEN
    RAISE_APPLICATION_ERROR(pkg_livestock_mgmt.c_err_duplicate,
      'Animal ' || p_tag_id || ' is already registered.');
  WHEN VALUE_ERROR THEN
    RAISE_APPLICATION_ERROR(pkg_livestock_mgmt.c_err_too_long,
      'A value is invalid or too long.');
  WHEN OTHERS THEN
    IF SQLCODE = -2291 THEN
      RAISE_APPLICATION_ERROR(pkg_livestock_mgmt.c_err_parent_missing,
        'The farm unit does not exist.');
    ELSIF SQLCODE = -12899 THEN
      RAISE_APPLICATION_ERROR(pkg_livestock_mgmt.c_err_too_long,
        'A value is too long.');
    ELSIF SQLCODE BETWEEN -20999 AND -20000 THEN
      RAISE;  -- already one of our messages, pass it on unchanged
    ELSE
      RAISE_APPLICATION_ERROR(pkg_livestock_mgmt.c_err_other,
        'Unexpected error: ' || SQLERRM);
    END IF;
END proc_register_animal;
/
SHOW ERRORS













Test



SET SERVEROUTPUT ON SIZE UNLIMITED
DECLARE
  v_tag   livestock_registry.tag_id%TYPE;
  v_unit  farm_units.unit_id%TYPE;
  v_breed breed.breed_name%TYPE;
  PROCEDURE show(p_test VARCHAR2, p_expected VARCHAR2, p_actual VARCHAR2) IS
  BEGIN
    DBMS_OUTPUT.PUT_LINE(RPAD(p_test,38) || RPAD(p_expected,11) ||
      CASE WHEN INSTR(p_actual, p_expected) > 0 THEN 'PASS  ' ELSE 'FAIL  ' END
      || SUBSTR(p_actual,1,70));
  END;
BEGIN
  SELECT MIN(unit_id) INTO v_unit FROM farm_units;
  SELECT MIN(breed_name) INTO v_breed FROM breed;
  DBMS_OUTPUT.PUT_LINE(RPAD('TEST',38) || RPAD('EXPECTED',11) || 'RESULT / ACTUAL');

  BEGIN v_tag := '  test_001 ';
        proc_register_animal(v_tag, v_breed, v_unit, 24);
        show('T01 register, tag cleaned (normal)','TEST_001','SUCCESS tag=' || v_tag);
  EXCEPTION WHEN OTHERS THEN show('T01 register, tag cleaned (normal)','TEST_001',SQLERRM); END;

  BEGIN v_tag := 'TEST_002';
        proc_register_animal(v_tag, v_breed, v_unit, 0);
        show('T02 age 0 months (edge)','SUCCESS','SUCCESS tag=' || v_tag);
  EXCEPTION WHEN OTHERS THEN show('T02 age 0 months (edge)','SUCCESS',SQLERRM); END;

  BEGIN v_tag := 'test_001';
        proc_register_animal(v_tag, v_breed, v_unit, 24);
        show('T03 duplicate tag (invalid)','ORA-20003','SUCCESS');
  EXCEPTION WHEN OTHERS THEN show('T03 duplicate tag (invalid)','ORA-20003',SQLERRM); END;

  BEGIN v_tag := 'TEST_003';
        proc_register_animal(v_tag, 'NO SUCH BREED', v_unit, 24);
        show('T04 unknown breed (invalid)','ORA-20002','SUCCESS');
  EXCEPTION WHEN OTHERS THEN show('T04 unknown breed (invalid)','ORA-20002',SQLERRM); END;

  BEGIN v_tag := 'TEST_004';
        proc_register_animal(v_tag, v_breed, 'NO_UNIT', 24);
        show('T05 unknown farm unit (invalid)','ORA-20005','SUCCESS');
  EXCEPTION WHEN OTHERS THEN show('T05 unknown farm unit (invalid)','ORA-20005',SQLERRM); END;

  BEGIN v_tag := 'TEST_005';
        proc_register_animal(v_tag, v_breed, v_unit, -1);
        show('T06 negative age (invalid)','ORA-20006','SUCCESS');
  EXCEPTION WHEN OTHERS THEN show('T06 negative age (invalid)','ORA-20006',SQLERRM); END;

  BEGIN v_tag := '   ';
        proc_register_animal(v_tag, v_breed, v_unit, 24);
        show('T07 blank tag (invalid)','ORA-20006','SUCCESS');
  EXCEPTION WHEN OTHERS THEN show('T07 blank tag (invalid)','ORA-20006',SQLERRM); END;

  BEGIN v_tag := RPAD('X', 200, 'X');
        proc_register_animal(v_tag, v_breed, v_unit, 24);
        show('T08 tag far too long (invalid)','ORA-2000','SUCCESS');
  EXCEPTION WHEN OTHERS THEN show('T08 tag far too long (invalid)','ORA-2000',SQLERRM); END;

  ROLLBACK;
  DBMS_OUTPUT.PUT_LINE('All test data rolled back.');
END;
/



---Then confirm nothing was left behind

SELECT COUNT(*) AS leftover FROM livestock_registry WHERE tag_id LIKE 'TEST\_%' ESCAPE '\';
SELECT COUNT(*) AS animals FROM livestock_registry;

