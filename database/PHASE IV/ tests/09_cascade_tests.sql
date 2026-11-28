ALTER TABLE livestock_registry DROP CONSTRAINT fk_reg_unit;
ALTER TABLE livestock_registry ADD CONSTRAINT fk_reg_unit FOREIGN KEY (unit_id) REFERENCES farm_units (unit_id);



SELECT COUNT(*) FROM production_log WHERE tag_id = 'CATTLE_000001';
DELETE FROM livestock_registry WHERE tag_id = 'CATTLE_000001';
SELECT COUNT(*) FROM production_log WHERE tag_id = 'CATTLE_000001';
ROLLBACK;



SELECT COUNT(*) FROM health_interventions WHERE vet_id IS NULL;
DELETE FROM veterinarian WHERE vet_id = (SELECT MIN(vet_id) FROM health_interventions);
SELECT COUNT(*) FROM health_interventions WHERE vet_id IS NULL;
ROLLBACK;


DELETE FROM farm_units WHERE unit_id = (SELECT MIN(unit_id) FROM livestock_registry);
ROLLBACK;
