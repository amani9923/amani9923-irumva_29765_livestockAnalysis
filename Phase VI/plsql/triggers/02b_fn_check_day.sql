/*
Name: Irumva Amani
Student ID: 29765
Group: B
Project: Livestock Production and Productivity Analysis System
Script: 02b_fn_check_day.sql
Purpose: Decide whether changes are allowed on a day. Returns
         'HOLIDAY'  - a public holiday in the upcoming month (checked first)
         'WEEKDAY'  - Monday to Friday
         'ALLOWED'  - weekend that is not a holiday
         The "upcoming month" is today up to the same date one month
         later (ADD_MONTHS), so it wraps correctly at month and year end.
*/
CREATE OR REPLACE FUNCTION fn_check_day (
  p_date IN DATE DEFAULT NULL
) RETURN VARCHAR2 AS
  v_day     DATE := TRUNC(NVL(p_date, pkg_rule_clock.today));
  v_from    DATE := pkg_rule_clock.today;
  v_to      DATE := ADD_MONTHS(pkg_rule_clock.today, 1);
  v_count   NUMBER;
BEGIN
  -- Rule 1: a holiday inside the upcoming month blocks changes
  SELECT COUNT(*) INTO v_count
  FROM   holidays
  WHERE  holiday_date = v_day
  AND    holiday_date BETWEEN v_from AND v_to;
  IF v_count > 0 THEN
    RETURN 'HOLIDAY';
  END IF;

  -- Rule 2: Monday to Friday. TRUNC(d) - TRUNC(d,'IW') is 0 for Monday
  -- and 6 for Sunday, so it does not depend on language settings.
  IF (v_day - TRUNC(v_day, 'IW')) BETWEEN 0 AND 4 THEN
    RETURN 'WEEKDAY';
  END IF;

  RETURN 'ALLOWED';
EXCEPTION
  WHEN OTHERS THEN
    RAISE_APPLICATION_ERROR(-20009, 'Unexpected error: ' || SQLERRM);
END fn_check_day;
/
SHOW ERRORS






Verfy



SET SERVEROUTPUT ON SIZE UNLIMITED
DECLARE
  PROCEDURE show(p_test VARCHAR2, p_expected VARCHAR2, p_actual VARCHAR2) IS
  BEGIN
    DBMS_OUTPUT.PUT_LINE(RPAD(p_test,48) || RPAD(p_expected,10) ||
      CASE WHEN p_actual = p_expected THEN 'PASS  ' ELSE 'FAIL  ' END || p_actual);
  END;
BEGIN
  DBMS_OUTPUT.PUT_LINE(RPAD('TEST (simulated today)',48) || RPAD('EXPECTED',10) || 'RESULT / ACTUAL');

  pkg_rule_clock.set_test_date(DATE '2026-11-30');
  show('T01 Mon 30 Nov 2026, weekday','WEEKDAY', fn_check_day);

  pkg_rule_clock.set_test_date(DATE '2026-12-05');
  show('T02 Sat 5 Dec 2026, weekend','ALLOWED', fn_check_day);

  pkg_rule_clock.set_test_date(DATE '2026-12-06');
  show('T03 Sun 6 Dec 2026, weekend','ALLOWED', fn_check_day);

  pkg_rule_clock.set_test_date(DATE '2026-12-25');
  show('T04 Fri 25 Dec 2026, holiday on a weekday','HOLIDAY', fn_check_day);

  pkg_rule_clock.set_test_date(DATE '2026-12-26');
  show('T05 Sat 26 Dec 2026, holiday on a weekend','HOLIDAY', fn_check_day);

  pkg_rule_clock.set_test_date(DATE '2026-12-28');
  show('T06 Mon 28 Dec 2026, weekday after holidays','WEEKDAY', fn_check_day);

  pkg_rule_clock.set_test_date(DATE '2026-12-31');
  show('T07 year end: 1 Jan 2027 holiday is in window','HOLIDAY', fn_check_day(DATE '2027-01-01'));
  show('T08 year end: Sun 3 Jan 2027, weekend','ALLOWED', fn_check_day(DATE '2027-01-03'));

  pkg_rule_clock.set_test_date(DATE '2026-11-30');
  show('T09 1 Jan 2027 is outside the upcoming month','WEEKDAY', fn_check_day(DATE '2027-01-01'));

  pkg_rule_clock.set_test_date(DATE '2026-12-05');
  show('T10 Sat 12 Dec 2026, normal weekend','ALLOWED', fn_check_day(DATE '2026-12-12'));

  pkg_rule_clock.clear_test_date;
  show('T11 real date used when no test date is set',
       CASE WHEN TO_NUMBER(TO_CHAR(SYSDATE,'D')) IS NOT NULL
            THEN fn_check_day(TRUNC(SYSDATE)) END, fn_check_day);
END;
/


























