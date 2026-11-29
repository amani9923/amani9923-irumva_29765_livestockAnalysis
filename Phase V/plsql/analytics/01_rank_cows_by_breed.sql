/*
Name: Irumva Amani
Student ID: 29765
Group: B
Project: Livestock Production and Productivity Analysis System
Script: 01_rank_cows_by_breed.sql
Business question: Which cows are the top milk producers within each breed?
Decision: Choose animals to keep for breeding; review the lowest producers.
*/
SELECT breed_name, tag_id, avg_yield,
       RANK() OVER (PARTITION BY breed_name ORDER BY avg_yield DESC) AS rank_in_breed
FROM  (SELECT b.breed_name, r.tag_id, ROUND(AVG(p.milk_yield), 2) AS avg_yield
       FROM   production_log p
       JOIN   livestock_registry r ON p.tag_id = r.tag_id
       JOIN   breed b              ON r.breed_id = b.breed_id
       GROUP  BY b.breed_name, r.tag_id)
ORDER  BY breed_name, rank_in_breed
FETCH FIRST 20 ROWS ONLY;
