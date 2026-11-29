/*
Name: Irumva Amani
Student ID: 29765
Group: B
Project: Livestock Production and Productivity Analysis System
Script: 04_ntile_feed_efficiency.sql
Business question: Which quarter of farm units is most or least feed-efficient?
Decision: Adjust feeding plans in the least efficient quarter.
*/
SELECT unit_id, litres_per_kg,
       NTILE(4) OVER (ORDER BY litres_per_kg DESC) AS efficiency_quartile
FROM  (SELECT u.unit_id,
              ROUND(SUM(p.milk_yield) /
                    NULLIF((SELECT SUM(f.amount_kg)
                            FROM   feed_consumption f
                            WHERE  f.unit_id = u.unit_id), 0), 3) AS litres_per_kg
       FROM   farm_units u
       JOIN   livestock_registry r ON r.unit_id = u.unit_id
       JOIN   production_log p     ON p.tag_id  = r.tag_id
       GROUP  BY u.unit_id)
WHERE  litres_per_kg IS NOT NULL
ORDER  BY efficiency_quartile, unit_id
FETCH FIRST 20 ROWS ONLY;
