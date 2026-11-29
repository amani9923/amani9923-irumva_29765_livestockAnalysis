
/*Name: Irumva Amani
Student ID: 29765
Group: B
Project: Livestock Production and Productivity Analysis System
Script: 01_pkg_livestock_mgmt_spec.sql
Purpose: Business-rule constants, error codes and a shared exception
         used by the Phase V procedures and functions.
/*
CREATE OR REPLACE PACKAGE pkg_livestock_mgmt AS
  -- Allowed daily milk yield in litres (matches the ck_prod_milk rule in Phase IV)
  c_min_yield          CONSTANT NUMBER      := 0;
  c_max_yield          CONSTANT NUMBER      := 100;

  -- User-defined error codes
  c_err_invalid_yield  CONSTANT PLS_INTEGER := -20001;
  c_err_not_found      CONSTANT PLS_INTEGER := -20002;
  c_err_duplicate      CONSTANT PLS_INTEGER := -20003;
  c_err_unit_missing   CONSTANT PLS_INTEGER := -20004;
  c_err_parent_missing CONSTANT PLS_INTEGER := -20005;
  c_err_invalid_input  CONSTANT PLS_INTEGER := -20006;
  c_err_too_long       CONSTANT PLS_INTEGER := -20007;
  c_err_other          CONSTANT PLS_INTEGER := -20009;

  -- User-defined exception for a yield outside the allowed range
  e_invalid_yield EXCEPTION;
END pkg_livestock_mgmt;
/
SHOW ERRORS












