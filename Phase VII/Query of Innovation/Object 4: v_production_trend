CREATE OR REPLACE VIEW v_production_trend AS
SELECT
    pl.log_date,
    COUNT(DISTINCT pl.tag_id) AS animals_milked,
    ROUND(SUM(pl.milk_yield), 2) AS total_milk,
    (SELECT ROUND(SUM(fc.amount_kg), 2) FROM feed_consumption fc WHERE fc.feed_date = pl.log_date) AS total_feed_kg
FROM production_log pl
WHERE pl.log_date >= TRUNC(SYSDATE) - 14
GROUP BY pl.log_date
ORDER BY pl.log_date DESC;
