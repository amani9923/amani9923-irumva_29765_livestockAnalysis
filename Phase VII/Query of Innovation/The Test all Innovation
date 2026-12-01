SET SERVEROUTPUT ON SIZE UNLIMITED
SET LINESIZE 200
SET PAGESIZE 100

-- ============================================================
-- TEST 1: DASHBOARD
-- ============================================================
PROMPT ===== TEST 1: DASHBOARD =====
SELECT unit_id, unit_name, total_animals, total_milk_today, feed_consumed_30d, milk_per_kg_feed
FROM   v_farm_dashboard
ORDER  BY total_milk_today DESC NULLS LAST, unit_id
FETCH FIRST 5 ROWS ONLY;


-- ============================================================
-- TEST 2: HEALTH ALERTS
-- ============================================================
PROMPT ===== TEST 2: HEALTH ALERTS =====
SELECT tag_id, breed_name, health_status, days_since_treatment
FROM   v_health_alerts
WHERE  health_status <> 'OK'
ORDER  BY days_since_treatment DESC NULLS FIRST
FETCH FIRST 10 ROWS ONLY;


-- ============================================================
-- TEST 3: PRODUCTIVITY RANK
-- ============================================================
PROMPT ===== TEST 3: PRODUCTIVITY RANK =====
SELECT lr.tag_id,
       ROUND(AVG(pl.milk_yield), 2) AS animal_30d_avg,
       fn_animal_productivity_rank(lr.tag_id) AS rank
FROM   livestock_registry lr
LEFT JOIN production_log pl ON pl.tag_id = lr.tag_id
                           AND pl.log_date >= TRUNC(SYSDATE) - 30
GROUP  BY lr.tag_id
HAVING AVG(pl.milk_yield) IS NOT NULL
   AND ROWNUM <= 5;


-- ============================================================
-- TEST 4: DAILY BRIEF (Prints to Script Output tab)
-- ============================================================
PROMPT ===== TEST 4: DAILY BRIEF =====
BEGIN
    proc_generate_daily_brief;
END;
/
