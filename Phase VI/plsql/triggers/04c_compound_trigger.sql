/*
Name: Irumva Amani
Student ID: 29765
Group: B
Project: Livestock Production and Productivity Analysis System
Script: 04c_compound_trigger.sql
Purpose: Compound trigger on PRODUCTION_LOG. BEFORE STATEMENT enforces the
         rule; AFTER EACH ROW counts the rows; AFTER STATEMENT writes ONE
         audit row with the number of rows changed.
*/
CREATE OR REPLACE TRIGGER trg_production_log_compound
FOR INSERT OR UPDATE OR DELETE ON production_log
COMPOUND TRIGGER

  g_operation VARCHAR2(10);
  g_rows      NUMBER := 0;     -- shared between the timing points

  BEFORE STATEMENT IS
  BEGIN
    g_rows := 0;
    g_operation := CASE WHEN INSERTING THEN 'INSERT'
                        WHEN UPDATING  THEN 'UPDATE'
                        ELSE 'DELETE' END;
    -- denied days raise an error here and are logged by the procedure;
    -- p_log_allowed => FALSE because allowed attempts are logged below
    proc_enforce_rule('PRODUCTION_LOG', g_operation, FALSE);
  END BEFORE STATEMENT;

  AFTER EACH ROW IS
  BEGIN
    g_rows := g_rows + 1;
  END AFTER EACH ROW;

  AFTER STATEMENT IS
  BEGIN
    proc_log_audit('PRODUCTION_LOG', g_operation, 'ALLOWED',
                   g_rows || ' row(s) changed');
  END AFTER STATEMENT;

END trg_production_log_compound;
/
SHOW ERRORS
