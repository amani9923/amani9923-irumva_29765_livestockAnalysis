CREATE OR REPLACE VIEW v_health_alerts AS
SELECT
    lr.tag_id,
    lr.unit_id,
    b.breed_name,
    b.species,
    MAX(hi.intervention_date) AS last_treatment,
    TRUNC(SYSDATE) - MAX(hi.intervention_date) AS days_since_treatment,
    CASE
        WHEN MAX(hi.intervention_date) IS NULL               THEN 'NEVER TREATED'
        WHEN TRUNC(SYSDATE) - MAX(hi.intervention_date) > 90 THEN 'OVERDUE'
        WHEN TRUNC(SYSDATE) - MAX(hi.intervention_date) > 60 THEN 'DUE SOON'
        ELSE 'OK'
    END AS health_status
FROM livestock_registry lr
JOIN breed b ON lr.breed_id = b.breed_id
LEFT JOIN health_interventions hi ON lr.tag_id = hi.tag_id
GROUP BY lr.tag_id, lr.unit_id, b.breed_name, b.species;

Test


