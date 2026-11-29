/*
Name: Irumva Amani
Student ID: 29765
Group: B
Project: Livestock Production and Productivity Analysis System
Script: 02_lag_yield_by_breed.sql
Business question: Is each breed's average yield rising or falling compared
                   with its previous recorded date?
Decision: Investigate feed or health for breeds with a sharp drop.
*/
SELECT breed_name, log_date, avg_yield,
       LAG(avg_yield) OVER (PARTITION BY breed_name ORDER BY log_date) AS previous_yield,
       ROUND(avg_yield - LAG(avg_yield) OVER (PARTITION BY breed_name ORDER BY log_date), 2) AS change
FROM  (SELECT b.breed_name, p.log_date, ROUND(AVG(p.milk_yield), 2) AS avg_yield
       FROM   production_log p
       JOIN   livestock_registry r ON p.tag_id = r.tag_id
       JOIN   breed b              ON r.breed_id = b.breed_id
       GROUP  BY b.breed_name, p.log_date)
ORDER  BY breed_name, log_date
FETCH FIRST 20 ROWS ONLY;
