SET SERVEROUTPUT ON SIZE UNLIMITED
DECLARE
  v NUMBER;
  v2 NUMBER;
BEGIN
  DBMS_OUTPUT.PUT_LINE('===== 1. ROW COUNTS =====');
  FOR r IN (SELECT 'staging_cattle' t, COUNT(*) n FROM staging_cattle
            UNION ALL SELECT 'farm_units', COUNT(*) FROM farm_units
            UNION ALL SELECT 'breed', COUNT(*) FROM breed
            UNION ALL SELECT 'livestock_registry', COUNT(*) FROM livestock_registry
            UNION ALL SELECT 'production_log', COUNT(*) FROM production_log
            UNION ALL SELECT 'feed_consumption', COUNT(*) FROM feed_consumption) LOOP
    DBMS_OUTPUT.PUT_LINE(RPAD(r.t,24) || r.n);
  END LOOP;
  DBMS_OUTPUT.PUT_LINE('===== 2. STAGING DUPLICATE CHECK =====');
  SELECT COUNT(*), COUNT(DISTINCT Cattle_ID) INTO v, v2 FROM staging_cattle;
  DBMS_OUTPUT.PUT_LINE('total rows = ' || v || ', distinct cattle = ' || v2);
  DBMS_OUTPUT.PUT_LINE('===== 3. ORPHAN CHECKS (all must be 0) =====');
  SELECT COUNT(*) INTO v FROM production_log p LEFT JOIN livestock_registry r ON p.tag_id = r.tag_id WHERE r.tag_id IS NULL;
  DBMS_OUTPUT.PUT_LINE('production_log without animal = ' || v);
  SELECT COUNT(*) INTO v FROM feed_consumption f LEFT JOIN farm_units u ON f.unit_id = u.unit_id WHERE u.unit_id IS NULL;
  DBMS_OUTPUT.PUT_LINE('feed_consumption without unit = ' || v);
  SELECT COUNT(*) INTO v FROM livestock_registry r LEFT JOIN farm_units u ON r.unit_id = u.unit_id WHERE u.unit_id IS NULL;
  DBMS_OUTPUT.PUT_LINE('registry without unit = ' || v);
  SELECT COUNT(*) INTO v FROM livestock_registry r LEFT JOIN breed b ON r.breed_id = b.breed_id WHERE b.breed_id IS NULL;
  DBMS_OUTPUT.PUT_LINE('registry without breed = ' || v);
  DBMS_OUTPUT.PUT_LINE('===== 4. CONSTRAINT STATUS =====');
  SELECT COUNT(*) INTO v FROM user_constraints;
  SELECT COUNT(*) INTO v2 FROM user_constraints WHERE status = 'ENABLED' AND validated = 'VALIDATED';
  DBMS_OUTPUT.PUT_LINE('total constraints = ' || v || ', ENABLED and VALIDATED = ' || v2);
  FOR r IN (SELECT constraint_name, table_name, status, validated FROM user_constraints
            WHERE status <> 'ENABLED' OR validated <> 'VALIDATED') LOOP
    DBMS_OUTPUT.PUT_LINE('PROBLEM: ' || r.constraint_name || ' on ' || r.table_name || ' - ' || r.status || ' / ' || r.validated);
  END LOOP;
  DBMS_OUTPUT.PUT_LINE('===== 5. JOIN (first 5 animals) =====');
  FOR r IN (SELECT r.tag_id, b.breed_name, u.unit_name FROM livestock_registry r
            JOIN breed b ON r.breed_id = b.breed_id JOIN farm_units u ON r.unit_id = u.unit_id
            WHERE ROWNUM <= 5) LOOP
    DBMS_OUTPUT.PUT_LINE(RPAD(r.tag_id,18) || RPAD(r.breed_name,20) || r.unit_name);
  END LOOP;
  DBMS_OUTPUT.PUT_LINE('===== 6. GROUP BY (average milk per breed) =====');
  FOR r IN (SELECT b.breed_name, COUNT(*) logs, ROUND(AVG(p.milk_yield),2) avg_y
            FROM production_log p JOIN livestock_registry r ON p.tag_id = r.tag_id
            JOIN breed b ON r.breed_id = b.breed_id
            GROUP BY b.breed_name ORDER BY avg_y DESC) LOOP
    DBMS_OUTPUT.PUT_LINE(RPAD(r.breed_name,22) || RPAD(r.logs,8) || r.avg_y);
  END LOOP;
  DBMS_OUTPUT.PUT_LINE('===== 7. SUBQUERY (logs above overall average) =====');
  SELECT COUNT(*) INTO v FROM production_log WHERE milk_yield > (SELECT AVG(milk_yield) FROM production_log);
  DBMS_OUTPUT.PUT_LINE('logs above average = ' || v);
  SELECT COUNT(*) INTO v FROM livestock_registry r WHERE EXISTS (SELECT 1 FROM production_log p WHERE p.tag_id = r.tag_id);
  DBMS_OUTPUT.PUT_LINE('animals with production logs (EXISTS) = ' || v);
  SELECT COUNT(*) INTO v FROM livestock_registry WHERE breed_id IN (SELECT breed_id FROM breed);
  DBMS_OUTPUT.PUT_LINE('animals with a valid breed (IN) = ' || v);
END;
/
