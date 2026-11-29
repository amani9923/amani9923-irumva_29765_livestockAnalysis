/*
Name: Irumva Amani | Student ID: 29765 | Group: B
Project: Livestock Production and Productivity Analysis System
Script: 04_fn_get_breed_id.sql
Purpose: Find a breed's ID from its name, ignoring case and extra spaces.
*/
CREATE OR REPLACE FUNCTION fn_get_breed_id (
  p_breed_name IN breed.breed_name%TYPE
) RETURN breed.breed_id%TYPE AS
  v_breed_id breed.breed_id%TYPE;
BEGIN
  SELECT breed_id INTO v_breed_id FROM breed
  WHERE  UPPER(breed_name) = UPPER(TRIM(p_breed_name));
  RETURN v_breed_id;
EXCEPTION
  WHEN NO_DATA_FOUND THEN
    RAISE_APPLICATION_ERROR(pkg_livestock_mgmt.c_err_not_found, 'Breed ' || p_breed_name || ' was not found.');
  WHEN TOO_MANY_ROWS THEN
    RAISE_APPLICATION_ERROR(pkg_livestock_mgmt.c_err_duplicate, 'More than one breed matches ' || p_breed_name || '.');
  WHEN OTHERS THEN
    RAISE_APPLICATION_ERROR(pkg_livestock_mgmt.c_err_other, 'Unexpected error: ' || SQLERRM);
END fn_get_breed_id;
/
SHOW ERRORS
