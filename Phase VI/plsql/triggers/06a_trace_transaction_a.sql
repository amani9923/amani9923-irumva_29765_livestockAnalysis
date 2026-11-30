/*
Name: Irumva Amani
Student ID: 29765
Group: B
Project: Livestock Production and Productivity Analysis System
Script: 06a_trace_transaction_a.sql
Purpose: Trace Transaction A: ONE update statement changing all rows.
*/
ALTER SESSION SET TRACEFILE_IDENTIFIER = 'TXN_A';
ALTER SESSION SET TIMED_STATISTICS = TRUE;
ALTER SESSION SET SQL_TRACE = TRUE;

BEGIN
  pkg_rule_clock.set_test_date(DATE '2026-12-05');   -- Saturday: allowed
END;
/
UPDATE production_log SET milk_yield = milk_yield;
ROLLBACK;

BEGIN
  pkg_rule_clock.clear_test_date;
END;
/
ALTER SESSION SET SQL_TRACE = FALSE;

SELECT value AS trace_file_a FROM v$diag_info WHERE name = 'Default Trace File';
