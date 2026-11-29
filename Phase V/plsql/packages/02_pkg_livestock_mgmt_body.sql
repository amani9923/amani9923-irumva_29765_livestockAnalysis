/*
Name: Irumva Amani
Student ID: 29765
Group: B
Project: Livestock Production and Productivity Analysis System
Script: 02_pkg_livestock_mgmt_body.sql
Purpose: Package body: one PRIVATE helper, a public function, and a bulk
         procedure using an explicit cursor, BULK COLLECT and FORALL.
*/
CREATE OR REPLACE PACKAGE BODY pkg_livestock_mgmt AS

  -- PRIVATE: not declared in the specification
  FUNCTION unit_exists (p_unit_id IN farm_units.unit_id%TYPE) RETURN BOOLEAN IS
    v_count NUMBER;
  BEGIN
    SELECT COUNT(*) INTO v_count FROM farm_units WHERE unit_id = p_unit_id;
    RETURN v_count > 0;
  END unit_exists;

  FUNCTION get_herd_size (p_unit_id IN farm_units.unit_id%TYPE) RETURN NUMBER IS
    v_size NUMBER;
  BEGIN
    IF NOT unit_exists(p_unit_id) THEN
      RAISE_APPLICATION_ERROR(c_err_unit_missing,
        'Farm unit ' || p_unit_id || ' was not found.');
    END IF;
    SELECT COUNT(*) INTO v_size FROM livestock_registry WHERE unit_id = p_unit_id;
    RETURN v_size;
  EXCEPTION
    WHEN OTHERS THEN
      IF SQLCODE BETWEEN -20999 AND -20000 THEN
        RAISE;
      ELSE
        RAISE_APPLICATION_ERROR(c_err_other, 'Unexpected error: ' || SQLERRM);
      END IF;
  END get_herd_size;

  PROCEDURE bulk_health_check (p_limit IN NUMBER, p_inserted OUT NUMBER) IS
    CURSOR cur_health_report IS
      SELECT r.tag_id
      FROM   livestock_registry r
      WHERE  NOT EXISTS (SELECT 1 FROM health_interventions h WHERE h.tag_id = r.tag_id)
      ORDER  BY r.tag_id;
    TYPE t_tags IS TABLE OF livestock_registry.tag_id%TYPE;
    v_tags t_tags;
  BEGIN
    SAVEPOINT sp_bulk_health;
    p_inserted := 0;
    IF p_limit IS NULL OR p_limit < 1 OR p_limit > c_max_batch THEN
      RAISE_APPLICATION_ERROR(c_err_invalid_input,
        'Limit must be between 1 and ' || c_max_batch || '.');
    END IF;
    OPEN cur_health_report;
    FETCH cur_health_report BULK COLLECT INTO v_tags LIMIT p_limit;
    CLOSE cur_health_report;
    FORALL i IN 1 .. v_tags.COUNT
      INSERT INTO health_interventions (tag_id, intervention_date, treatment, dosage)
      VALUES (v_tags(i), SYSDATE, 'Routine check', NULL);
    p_inserted := v_tags.COUNT;
  EXCEPTION
    WHEN OTHERS THEN
      IF cur_health_report%ISOPEN THEN
        CLOSE cur_health_report;
      END IF;
      ROLLBACK TO sp_bulk_health;
      p_inserted := 0;
      IF SQLCODE BETWEEN -20999 AND -20000 THEN
        RAISE;
      ELSE
        RAISE_APPLICATION_ERROR(c_err_other, 'Unexpected error: ' || SQLERRM);
      END IF;
  END bulk_health_check;

END pkg_livestock_mgmt;
/
SHOW ERRORS
