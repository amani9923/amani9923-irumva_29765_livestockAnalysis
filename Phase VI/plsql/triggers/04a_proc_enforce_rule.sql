/*
Name: Irumva Amani
Student ID: 29765
Group: B
Project: Livestock Production and Productivity Analysis System
Script: 04a_proc_enforce_rule.sql
Purpose: Apply the weekday/holiday rule. Logs every attempt. Denied
         attempts raise a clear error; allowed attempts are logged by
         the caller (or here for simple triggers).
*/
CREATE OR REPLACE PROCEDURE proc_enforce_rule (
  p_table     IN VARCHAR2,
  p_operation IN VARCHAR2,
  p_log_allowed IN BOOLEAN DEFAULT TRUE
) AS
  v_status VARCHAR2(10);
BEGIN
  v_status := fn_check_day;

  IF v_status = 'WEEKDAY' THEN
    proc_log_audit(p_table, p_operation, 'DENIED', 'Weekday (Monday to Friday)');
    RAISE_APPLICATION_ERROR(-20020,
      'Denied: ' || p_operation || ' on ' || p_table
      || ' is not allowed on weekdays (Monday to Friday).');
  ELSIF v_status = 'HOLIDAY' THEN
    proc_log_audit(p_table, p_operation, 'DENIED', 'Public holiday');
    RAISE_APPLICATION_ERROR(-20021,
      'Denied: ' || p_operation || ' on ' || p_table
      || ' is not allowed on a public holiday.');
  END IF;

  IF p_log_allowed THEN
    proc_log_audit(p_table, p_operation, 'ALLOWED', 'Weekend, not a holiday');
  END IF;
END proc_enforce_rule;
/
SHOW ERRORS
