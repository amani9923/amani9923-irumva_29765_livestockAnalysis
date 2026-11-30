/*
Name: Irumva Amani
Student ID: 29765
Group: B
Project: Livestock Production and Productivity Analysis System
Script: 02a_pkg_rule_clock.sql
Purpose: Gives the business rule "today". Normally the real date, but a
         test date can be set for the session so weekend and holiday
         behaviour can be tested on a normal weekday.
*/
CREATE OR REPLACE PACKAGE pkg_rule_clock AS
  PROCEDURE set_test_date (p_date IN DATE);
  PROCEDURE clear_test_date;
  FUNCTION  today RETURN DATE;
END pkg_rule_clock;
/
CREATE OR REPLACE PACKAGE BODY pkg_rule_clock AS
  g_test_date DATE := NULL;   -- NULL means "use the real date"

  PROCEDURE set_test_date (p_date IN DATE) IS
  BEGIN
    g_test_date := TRUNC(p_date);
  END set_test_date;

  PROCEDURE clear_test_date IS
  BEGIN
    g_test_date := NULL;
  END clear_test_date;

  FUNCTION today RETURN DATE IS
  BEGIN
    RETURN TRUNC(NVL(g_test_date, SYSDATE));
  END today;
END pkg_rule_clock;
/
SHOW ERRORS
