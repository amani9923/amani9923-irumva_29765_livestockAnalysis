/*
Name: Irumva Amani
Student ID: 29765
Group: B
Project: Livestock Production and Productivity Analysis System
Script: 03_running_total_by_unit.sql
Business question: How much milk has each farm unit produced cumulatively?
Decision: Track production against targets and spot slow units.
*/
SELECT r.unit_id, p.log_date, p.milk_yield,
       SUM(p.milk_yield) OVER (PARTITION BY r.unit_id
                               ORDER BY p.log_date, p.tag_id) AS running_total
FROM   production_log p
JOIN   livestock_registry r ON p.tag_id = r.tag_id
ORDER  BY r.unit_id, p.log_date, p.tag_id
FETCH FIRST 20 ROWS ONLY;
