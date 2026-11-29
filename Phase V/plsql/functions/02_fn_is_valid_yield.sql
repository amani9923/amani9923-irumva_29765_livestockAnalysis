/*
Name: Irumva Amani | Student ID: 29765 | Group: B
Project: Livestock Production and Productivity Analysis System
Script: 02_fn_is_valid_yield.sql
Purpose: Returns 'Y' if a milk yield is inside the allowed range, else 'N'.
*/
CREATE OR REPLACE FUNCTION fn_is_valid_yield (p_yield IN NUMBER)
RETURN VARCHAR2 AS
BEGIN
  IF p_yield IS NULL THEN
    RETURN 'N';
  ELSIF p_yield BETWEEN pkg_livestock_mgmt.c_min_yield AND pkg_livestock_mgmt.c_max_yield THEN
    RETURN 'Y';
  ELSE
    RETURN 'N';
  END IF;
EXCEPTION
  WHEN VALUE_ERROR THEN RETURN 'N';
  WHEN OTHERS THEN
    RAISE_APPLICATION_ERROR(pkg_livestock_mgmt.c_err_other, 'Unexpected error: ' || SQLERRM);
END fn_is_valid_yield;
/
SHOW ERRORS
