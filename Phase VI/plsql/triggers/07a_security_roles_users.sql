/*
Name: Irumva Amani
Student ID: 29765
Group: B
Project: Livestock Production and Productivity Analysis System
Script: 07a_security_roles_users.sql
Purpose: Least-privilege access control using roles. Passwords are
         lab-only values; never use weak passwords on a real system.
*/
CREATE ROLE role_livestock_reader;
CREATE ROLE role_livestock_clerk;

-- Reader: read-only on the livestock tables
GRANT SELECT ON farm_units           TO role_livestock_reader;
GRANT SELECT ON breed                TO role_livestock_reader;
GRANT SELECT ON veterinarian         TO role_livestock_reader;
GRANT SELECT ON livestock_registry   TO role_livestock_reader;
GRANT SELECT ON production_log       TO role_livestock_reader;
GRANT SELECT ON health_interventions TO role_livestock_reader;
GRANT SELECT ON breeding_log         TO role_livestock_reader;
GRANT SELECT ON feed_consumption     TO role_livestock_reader;

-- Clerk: everything the reader has, plus the right to call the procedures
-- (the procedures change data; the clerk gets no INSERT/UPDATE/DELETE)
GRANT role_livestock_reader TO role_livestock_clerk;
GRANT EXECUTE ON proc_log_daily_yield        TO role_livestock_clerk;
GRANT EXECUTE ON proc_add_health_intervention TO role_livestock_clerk;

CREATE USER app_reader  IDENTIFIED BY "Reader#2026";
CREATE USER app_clerk   IDENTIFIED BY "Clerk#2026";
CREATE USER app_nopriv  IDENTIFIED BY "Nopriv#2026";

GRANT CREATE SESSION TO app_reader;
GRANT CREATE SESSION TO app_clerk;
GRANT CREATE SESSION TO app_nopriv;

GRANT role_livestock_reader TO app_reader;
GRANT role_livestock_clerk  TO app_clerk;
-- app_nopriv gets nothing except the right to log in
