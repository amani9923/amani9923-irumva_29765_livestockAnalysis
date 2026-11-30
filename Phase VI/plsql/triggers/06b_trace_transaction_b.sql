/*
Name: Irumva Amani
Student ID: 29765
Group: B
Project: Livestock Production and Productivity Analysis System
Script: 06b_trace_transaction_b.sql
Purpose: Trace Transaction B: 20 separate single-row updates in a loop.
*/
ALTER SESSION SET TRACEFILE_IDENTIFIER = 'TXN_B';
ALTER SESSION SET TIMED_STATISTICS = TRUE;
ALTER SESSION SET SQL_TRACE = TRUE;

BEGIN
  pkg_rule_clock.set_test_date(DATE '2026-12-05');   -- Saturday: allowed
  FOR r IN (SELECT tag_id, log_date FROM production_log WHERE ROWNUM <= 20) LOOP
    UPDATE production_log SET milk_yield = milk_yield
    WHERE  tag_id = r.tag_id AND log_date = r.log_date;
  END LOOP;
  ROLLBACK;
  pkg_rule_clock.clear_test_date;
END;
/
ALTER SESSION SET SQL_TRACE = FALSE;

SELECT value AS trace_file_b FROM v$diag_info WHERE name = 'Default Trace File';
