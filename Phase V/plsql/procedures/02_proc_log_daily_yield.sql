/*
Name: Irumva Amani
Student ID: 29765
Group: B
Project: Livestock Production and Productivity Analysis System
Script: 02_proc_log_daily_yield.sql
Purpose: Record one animal's milk yield for a day, rejecting
         out-of-range yields, unknown animals and duplicates.
*/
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
    END IF;
END proc_log_daily_yield;
/
SHOW ERRORS
