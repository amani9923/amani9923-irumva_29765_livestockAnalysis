/*
Name: Irumva Amani
Student ID: 29765
Group: B
Project: Livestock Production and Productivity Analysis System
Script: 01_holidays_audit_tables.sql
Purpose: Phase VI - HOLIDAYS table (public holidays) and AUDIT_LOG table
         (every INSERT, UPDATE and DELETE attempt, allowed or denied).
*/

-- HOLIDAYS: dates on which changes are blocked
CREATE TABLE holidays (
  holiday_id   NUMBER GENERATED ALWAYS AS IDENTITY,
  holiday_date DATE          NOT NULL,
  holiday_name VARCHAR2(100) NOT NULL,
  CONSTRAINT pk_holidays      PRIMARY KEY (holiday_id),
  CONSTRAINT uq_holidays_date UNIQUE (holiday_date)
);

-- AUDIT_LOG: one row per attempt
CREATE TABLE audit_log (
  log_id      NUMBER GENERATED ALWAYS AS IDENTITY,
  db_user     VARCHAR2(30)   DEFAULT USER NOT NULL,
  action_time TIMESTAMP      DEFAULT SYSTIMESTAMP NOT NULL,
  table_name  VARCHAR2(30)   NOT NULL,
  operation   VARCHAR2(10)   NOT NULL,
  result      VARCHAR2(10)   NOT NULL,
  reason      VARCHAR2(200),
  CONSTRAINT pk_audit_log           PRIMARY KEY (log_id),
  CONSTRAINT ck_audit_log_operation CHECK (operation IN ('INSERT','UPDATE','DELETE')),
  CONSTRAINT ck_audit_log_result    CHECK (result IN ('ALLOWED','DENIED'))
);

-- Public holidays (fixed-date holidays of Rwanda, December 2026 to 2027)
INSERT INTO holidays (holiday_date, holiday_name) VALUES (DATE '2026-12-25', 'Christmas Day');
INSERT INTO holidays (holiday_date, holiday_name) VALUES (DATE '2026-12-26', 'Boxing Day');
INSERT INTO holidays (holiday_date, holiday_name) VALUES (DATE '2027-01-01', 'New Year''s Day');
INSERT INTO holidays (holiday_date, holiday_name) VALUES (DATE '2027-01-02', 'Day after New Year');
INSERT INTO holidays (holiday_date, holiday_name) VALUES (DATE '2027-02-01', 'National Heroes Day');
INSERT INTO holidays (holiday_date, holiday_name) VALUES (DATE '2027-04-07', 'Genocide Memorial Day');
INSERT INTO holidays (holiday_date, holiday_name) VALUES (DATE '2027-05-01', 'Labour Day');
INSERT INTO holidays (holiday_date, holiday_name) VALUES (DATE '2027-07-01', 'Independence Day');
INSERT INTO holidays (holiday_date, holiday_name) VALUES (DATE '2027-07-04', 'Liberation Day');
COMMIT;


Verfy

SELECT table_name, constraint_name, constraint_type, status
FROM   user_constraints
WHERE  table_name IN ('HOLIDAYS','AUDIT_LOG')
ORDER  BY table_name, constraint_type;

SELECT holiday_date, holiday_name FROM holidays ORDER BY holiday_date;








