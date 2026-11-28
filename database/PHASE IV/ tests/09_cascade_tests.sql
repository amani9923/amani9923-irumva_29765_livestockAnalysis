SET SERVEROUTPUT ON SIZE UNLIMITED
DECLARE
  v_vet    veterinarian.vet_id%TYPE;
  v_unit   farm_units.unit_id%TYPE;
  v_before NUMBER;
  v_after  NUMBER;
BEGIN
  DBMS_OUTPUT.PUT_LINE('===== FK DELETE RULES =====');
  FOR r IN (SELECT c.constraint_name cn, c.table_name child, p.table_name parent, NVL(c.delete_rule,'NO ACTION') rule
            FROM user_constraints c JOIN user_constraints p ON c.r_constraint_name = p.constraint_name
            WHERE c.constraint_type = 'R' ORDER BY p.table_name, c.table_name) LOOP
    DBMS_OUTPUT.PUT_LINE(RPAD(r.cn,22) || RPAD(r.child,22) || RPAD(r.parent,22) || r.rule);
  END LOOP;
  DBMS_OUTPUT.PUT_LINE('===== TEST 1: ON DELETE CASCADE =====');
  SELECT COUNT(*) INTO v_before FROM production_log WHERE tag_id = 'CATTLE_000001';
  DELETE FROM livestock_registry WHERE tag_id = 'CATTLE_000001';
  SELECT COUNT(*) INTO v_after FROM production_log WHERE tag_id = 'CATTLE_000001';
  DBMS_OUTPUT.PUT_LINE('Cow deleted. Production logs before = ' || v_before || ', after = ' || v_after);
  ROLLBACK;
  DBMS_OUTPUT.PUT_LINE('===== TEST 2: ON DELETE SET NULL =====');
  INSERT INTO veterinarian (vet_name, license_number) VALUES ('Dr Test', 'LIC-9001');
  SELECT MAX(vet_id) INTO v_vet FROM veterinarian;
  INSERT INTO health_interventions (tag_id, vet_id, intervention_date, treatment, dosage)
  VALUES ((SELECT MIN(tag_id) FROM livestock_registry), v_vet, SYSDATE, 'Vaccination', '5ml');
  SELECT COUNT(*) INTO v_before FROM health_interventions WHERE vet_id = v_vet;
  DELETE FROM veterinarian WHERE vet_id = v_vet;
  SELECT COUNT(*) INTO v_after FROM health_interventions WHERE vet_id IS NULL;
  DBMS_OUTPUT.PUT_LINE('Vet deleted. Records linked before = ' || v_before || ', kept with NULL vet after = ' || v_after);
  ROLLBACK;
  DBMS_OUTPUT.PUT_LINE('===== TEST 3: NO ACTION =====');
  SELECT MIN(unit_id) INTO v_unit FROM livestock_registry;
  BEGIN
    DELETE FROM farm_units WHERE unit_id = v_unit;
    DBMS_OUTPUT.PUT_LINE('Delete was allowed');
  EXCEPTION
    WHEN OTHERS THEN
      DBMS_OUTPUT.PUT_LINE('Delete rejected: ' || SQLERRM);
  END;
  ROLLBACK;
  DBMS_OUTPUT.PUT_LINE('===== DATA UNCHANGED CHECK =====');
  SELECT COUNT(*) INTO v_before FROM livestock_registry;
  SELECT COUNT(*) INTO v_after FROM production_log;
  DBMS_OUTPUT.PUT_LINE('registry = ' || v_before || ', production_log = ' || v_after);
  SELECT COUNT(*) INTO v_before FROM health_interventions;
  DBMS_OUTPUT.PUT_LINE('health_interventions = ' || v_before);
END;
/
