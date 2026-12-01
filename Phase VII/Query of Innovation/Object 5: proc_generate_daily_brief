CREATE OR REPLACE PROCEDURE proc_generate_daily_brief AS
    v_units NUMBER; v_milk NUMBER; v_alerts NUMBER; v_top VARCHAR2(200);
BEGIN
    SELECT COUNT(*) INTO v_units FROM farm_units;
    SELECT NVL(SUM(milk_yield), 0) INTO v_milk FROM production_log WHERE log_date = TRUNC(SYSDATE);
    SELECT COUNT(*) INTO v_alerts FROM v_health_alerts WHERE health_status IN ('OVERDUE', 'NEVER TREATED');
    BEGIN
        SELECT unit_name || ' (' || total_milk_today || ' L)' INTO v_top FROM v_farm_dashboard ORDER BY total_milk_today DESC NULLS LAST FETCH FIRST 1 ROW ONLY;
    EXCEPTION WHEN NO_DATA_FOUND THEN v_top := '(no data)';
    END;
    DBMS_OUTPUT.PUT_LINE('==================================================');
    DBMS_OUTPUT.PUT_LINE('DAILY FARM BRIEF - ' || TO_CHAR(SYSDATE, 'Day DD Mon YYYY'));
    DBMS_OUTPUT.PUT_LINE('Farm units         : ' || v_units);
    DBMS_OUTPUT.PUT_LINE('Milk produced today: ' || v_milk || ' L');
    DBMS_OUTPUT.PUT_LINE('Top unit today     : ' || v_top);
    DBMS_OUTPUT.PUT_LINE('Health alerts      : ' || v_alerts || ' animals need attention');
END proc_generate_daily_brief;
