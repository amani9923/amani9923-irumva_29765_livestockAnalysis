
Name: Irumva Amani

Project: Livestock Production and Productivity Analysis System
Script: proc_add_health_intervention.sql
Purpose: Record a treatment for an animal and return the new
         intervention ID through an OUT parameter.

CREATE OR REPLACE PROCEDURE proc_add_health_intervention (
  p_tag_id          IN  livestock_registry.tag_id%TYPE,
  p_vet_id          IN  health_interventions.vet_id%TYPE,
  p_treatment       IN  health_interventions.treatment%TYPE,
  p_dosage          IN  health_interventions.dosage%TYPE,
  p_intervention_id OUT health_interventions.intervention_id%TYPE
) AS
  v_count NUMBER;
BEGIN
  -- Rule: the animal must exist
  SELECT COUNT(*) INTO v_count
  FROM   livestock_registry
  WHERE  tag_id = p_tag_id;
  IF v_count = 0 THEN
    RAISE NO_DATA_FOUND;
  END IF;

  -- The vet is optional (vet_id may be NULL, FK is ON DELETE SET NULL).
  -- If a vet is given, the foreign key rejects an unknown vet (ORA-02291).
  -- No COMMIT here: the calling program decides (Design Question 5)
  INSERT INTO health_interventions
         (tag_id, vet_id, intervention_date, treatment, dosage)
  VALUES (p_tag_id, p_vet_id, SYSDATE, p_treatment, p_dosage)
  RETURNING intervention_id INTO p_intervention_id;

EXCEPTION
  WHEN NO_DATA_FOUND THEN
    RAISE_APPLICATION_ERROR(pkg_livestock_mgmt.c_err_not_found,
      'Animal ' || p_tag_id || ' was not found.');
  WHEN OTHERS THEN
    IF SQLCODE = -2291 THEN
      RAISE_APPLICATION_ERROR(pkg_livestock_mgmt.c_err_parent_missing,
        'The referenced vet or animal does not exist.');
    ELSIF SQLCODE = -12899 THEN
      RAISE_APPLICATION_ERROR(pkg_livestock_mgmt.c_err_too_long,
        'The treatment or dosage text is too long.');
    ELSE
      RAISE_APPLICATION_ERROR(pkg_livestock_mgmt.c_err_other,
        'Unexpected error: ' || SQLERRM);
    END IF;
END proc_add_health_intervention;
/
SHOW ERRORS













Test

SET SERVEROUTPUT ON SIZE UNLIMITED
DECLARE
  v_tag livestock_registry.tag_id%TYPE;
  v_vet veterinarian.vet_id%TYPE;
  v_id  health_interventions.intervention_id%TYPE;
  PROCEDURE show(p_test VARCHAR2, p_expected VARCHAR2, p_actual VARCHAR2) IS
  BEGIN
    DBMS_OUTPUT.PUT_LINE(RPAD(p_test,38) || RPAD(p_expected,11) ||
      CASE WHEN INSTR(p_actual, p_expected) > 0 THEN 'PASS  ' ELSE 'FAIL  ' END
      || SUBSTR(p_actual,1,70));
  END;
BEGIN
  SELECT MIN(tag_id) INTO v_tag FROM livestock_registry;
  INSERT INTO veterinarian (vet_name, license_number) VALUES ('Dr Test', 'LIC-TEST');
  SELECT MAX(vet_id) INTO v_vet FROM veterinarian;
  DBMS_OUTPUT.PUT_LINE(RPAD('TEST',38) || RPAD('EXPECTED',11) || 'RESULT / ACTUAL');

  BEGIN proc_add_health_intervention(v_tag, v_vet, 'Vaccination', '5ml', v_id);
        show('T01 treatment with vet (normal)','SUCCESS','SUCCESS id=' || v_id);
  EXCEPTION WHEN OTHERS THEN show('T01 treatment with vet (normal)','SUCCESS',SQLERRM); END;

  BEGIN proc_add_health_intervention(v_tag, NULL, 'Deworming', '10ml', v_id);
        show('T02 no vet given (normal)','SUCCESS','SUCCESS id=' || v_id);
  EXCEPTION WHEN OTHERS THEN show('T02 no vet given (normal)','SUCCESS',SQLERRM); END;

  BEGIN proc_add_health_intervention(v_tag, v_vet, NULL, NULL, v_id);
        show('T03 treatment and dosage NULL (edge)','SUCCESS','SUCCESS id=' || v_id);
  EXCEPTION WHEN OTHERS THEN show('T03 treatment and dosage NULL (edge)','SUCCESS',SQLERRM); END;

  BEGIN proc_add_health_intervention('GHOST_COW', v_vet, 'Vaccination', '5ml', v_id);
        show('T04 unknown animal (invalid)','ORA-20002','SUCCESS');
  EXCEPTION WHEN OTHERS THEN show('T04 unknown animal (invalid)','ORA-20002',SQLERRM); END;

  BEGIN proc_add_health_intervention(v_tag, -999, 'Vaccination', '5ml', v_id);
        show('T05 unknown vet (invalid)','ORA-20005','SUCCESS');
  EXCEPTION WHEN OTHERS THEN show('T05 unknown vet (invalid)','ORA-20005',SQLERRM); END;

  BEGIN proc_add_health_intervention(NULL, v_vet, 'Vaccination', '5ml', v_id);
        show('T06 NULL animal tag (invalid)','ORA-20002','SUCCESS');
  EXCEPTION WHEN OTHERS THEN show('T06 NULL animal tag (invalid)','ORA-20002',SQLERRM); END;

  ROLLBACK;
  DBMS_OUTPUT.PUT_LINE('All test data rolled back.');
END;
/



---Then confirm nothing was left behind


SELECT COUNT(*) AS health_rows FROM health_interventions;
SELECT COUNT(*) AS test_vets FROM veterinarian WHERE license_number = 'LIC-TEST';
