/*
Name: Irumva Amani | Student ID: 29765 | Group: B
Project: Livestock Production and Productivity Analysis System
Script: 03_fn_get_animal_age_months.sql
Purpose: Age of an animal in whole months, calculated from its birth date.
*/
CREATE OR REPLACE FUNCTION fn_get_animal_age_months (
  p_tag_id IN livestock_registry.tag_id%TYPE
) RETURN NUMBER AS
  v_birth livestock_registry.birth_date%TYPE;
BEGIN
  SELECT birth_date INTO v_birth FROM livestock_registry WHERE tag_id = p_tag_id;
  IF v_birth IS NULL THEN
    RETURN NULL;
  END IF;
  RETURN TRUNC(MONTHS_BETWEEN(SYSDATE, v_birth));
EXCEPTION
  WHEN NO_DATA_FOUND THEN
    RAISE_APPLICATION_ERROR(pkg_livestock_mgmt.c_err_not_found, 'Animal ' || p_tag_id || ' was not found.');
  WHEN OTHERS THEN
    RAISE_APPLICATION_ERROR(pkg_livestock_mgmt.c_err_other, 'Unexpected error: ' || SQLERRM);
END fn_get_animal_age_months;
/
SHOW ERRORS
