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
    END IF;
END proc_move_animals;
/
SHOW ERRORS
