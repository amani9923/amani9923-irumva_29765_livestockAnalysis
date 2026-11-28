-- 1. PRIMARY KEY
INSERT INTO livestock_registry SELECT * FROM livestock_registry WHERE ROWNUM = 1;

-- 2. FOREIGN KEY
INSERT INTO production_log (tag_id, log_date, milk_yield) VALUES ('GHOST_COW_999', SYSDATE, 10.0);

-- 3. UNIQUE
UPDATE breed SET breed_name = (SELECT MIN(breed_name) FROM breed)
WHERE breed_name <> (SELECT MIN(breed_name) FROM breed) AND ROWNUM = 1;

-- 4. CHECK
UPDATE production_log SET milk_yield = -5 WHERE ROWNUM = 1;

-- 5. NOT NULL
INSERT INTO veterinarian (vet_name, license_number) VALUES (NULL, 'LIC-999');

-- 6. DEFAULT values defined
SELECT table_name, column_name, data_default FROM user_tab_columns WHERE data_default IS NOT NULL;

ROLLBACK;

-- 7. Constraint status
SELECT constraint_name, constraint_type, table_name, status, validated
FROM user_constraints
WHERE table_name IN ('FARM_UNITS','BREED','VETERINARIAN','LIVESTOCK_REGISTRY','PRODUCTION_LOG','HEALTH_INTERVENTIONS','BREEDING_LOG','FEED_CONSUMPTION')
ORDER BY table_name, constraint_type;
