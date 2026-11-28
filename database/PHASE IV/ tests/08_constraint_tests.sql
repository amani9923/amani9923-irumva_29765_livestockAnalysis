
Project: Livestock Production and Productivity Analysis System
Script: 08_constraint_tests.sql
Purpose: Prove that each constraint type rejects invalid data.


ALTER SESSION SET CONTAINER = tue_29765_irumva_livestock_db;

-- TEST 1: PRIMARY KEY
INSERT INTO livestock_registry
  SELECT * FROM livestock_registry WHERE ROWNUM = 1;

-- TEST 2: FOREIGN KEY
INSERT INTO production_log (tag_id, log_date, milk_yield)
  VALUES ('GHOST_COW_999', SYSDATE, 10.0);

-- TEST 3: UNIQUE
UPDATE breed
   SET breed_name = (SELECT MIN(breed_name) FROM breed)
 WHERE breed_name <> (SELECT MIN(breed_name) FROM breed)
   AND ROWNUM = 1;

-- TEST 4: CHECK
UPDATE production_log SET milk_yield = -5 WHERE ROWNUM = 1;

-- TEST 5: NOT NULL
INSERT INTO veterinarian (vet_name, license_number)
  VALUES (NULL, 'LIC-999');

ROLLBACK;
