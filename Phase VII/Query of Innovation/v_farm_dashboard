CREATE OR REPLACE VIEW v_farm_dashboard AS
SELECT
    fu.unit_id,
    fu.unit_name,
    fu.location,
    COUNT(DISTINCT lr.tag_id) AS total_animals,
    COUNT(DISTINCT lr.tag_id) AS active_animals,
    NVL(SUM(pl.milk_yield), 0) AS total_milk_today,
    ROUND(NVL(AVG(pl.milk_yield), 0), 2) AS avg_milk_per_animal,
    COUNT(DISTINCT hi.intervention_id) AS health_events_30d,
    (SELECT ROUND(NVL(SUM(fc.amount_kg), 0), 2)
       FROM feed_consumption fc
      WHERE fc.unit_id = fu.unit_id
        AND fc.feed_date >= TRUNC(SYSDATE) - 30) AS feed_consumed_30d,
    CASE
        WHEN (SELECT SUM(fc.amount_kg) FROM feed_consumption fc WHERE fc.unit_id = fu.unit_id AND fc.feed_date >= TRUNC(SYSDATE) - 30) IS NULL 
             OR (SELECT SUM(fc.amount_kg) FROM feed_consumption fc WHERE fc.unit_id = fu.unit_id AND fc.feed_date >= TRUNC(SYSDATE) - 30) = 0 
        THEN NULL
        ELSE ROUND(NVL(SUM(pl.milk_yield), 0) / 
             (SELECT SUM(fc.amount_kg) FROM feed_consumption fc WHERE fc.unit_id = fu.unit_id AND fc.feed_date >= TRUNC(SYSDATE) - 30), 2)
    END AS milk_per_kg_feed
FROM farm_units fu
LEFT JOIN livestock_registry lr ON fu.unit_id = lr.unit_id
LEFT JOIN production_log pl ON lr.tag_id = pl.tag_id AND pl.log_date = TRUNC(SYSDATE)
LEFT JOIN health_interventions hi ON lr.tag_id = hi.tag_id AND hi.intervention_date >= TRUNC(SYSDATE) - 30
GROUP BY fu.unit_id, fu.unit_name, fu.location;





Test



SELECT unit_id, unit_name, total_animals, total_milk_today, feed_consumed_30d, milk_per_kg_feed
FROM   v_farm_dashboard
ORDER  BY total_milk_today DESC NULLS LAST, unit_id
FETCH FIRST 5 ROWS ONLY;
