CREATE OR REPLACE FUNCTION fn_animal_productivity_rank (p_tag_id IN VARCHAR2) RETURN VARCHAR2 AS
    v_avg_yield NUMBER;
    v_global_avg NUMBER;
BEGIN
    SELECT AVG(pl.milk_yield) INTO v_avg_yield FROM production_log pl WHERE pl.tag_id = p_tag_id AND pl.log_date >= TRUNC(SYSDATE) - 30;
    SELECT AVG(pl.milk_yield) INTO v_global_avg FROM production_log pl WHERE pl.log_date >= TRUNC(SYSDATE) - 30;
    IF v_avg_yield IS NULL OR v_global_avg IS NULL OR v_global_avg = 0 THEN RETURN 'NO DATA';
    ELSIF v_avg_yield >= v_global_avg * 1.10 THEN RETURN 'EXCELLENT';
    ELSIF v_avg_yield >= v_global_avg * 0.90 THEN RETURN 'GOOD';
    ELSIF v_avg_yield >= v_global_avg * 0.70 THEN RETURN 'BELOW AVERAGE';
    ELSE RETURN 'POOR';
    END IF;
EXCEPTION WHEN NO_DATA_FOUND THEN RETURN 'UNKNOWN TAG';
END fn_animal_productivity_rank;
