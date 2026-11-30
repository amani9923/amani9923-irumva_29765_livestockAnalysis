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




Test

SET SERVEROUTPUT ON SIZE UNLIMITED
DECLARE
  v_n NUMBER;
  v_x VARCHAR2(100);
  PROCEDURE show(p_test VARCHAR2, p_expected VARCHAR2, p_actual VARCHAR2) IS
  BEGIN
    DBMS_OUTPUT.PUT_LINE(RPAD(p_test,52) || RPAD(p_expected,11) ||
      CASE WHEN INSTR(p_actual, p_expected) > 0 THEN 'PASS  ' ELSE 'FAIL  ' END
      || SUBSTR(p_actual,1,60));
  END;
BEGIN
  DBMS_OUTPUT.PUT_LINE(RPAD('TEST',52) || RPAD('EXPECTED',11) || 'RESULT / ACTUAL');

  proc_find_animals_unsafe('CATTLE_000001', v_n);
  show('T01 normal input, unsafe version','rows=1','rows=' || v_n);

  proc_find_animals_unsafe('x'' OR ''1''=''1', v_n);
  show('T02 ATTACK works on the UNSAFE version (demo)','rows=862','rows=' || v_n);

  proc_find_animals_safe('CATTLE_000001', v_n);
  show('T03 normal input, safe version','rows=1','rows=' || v_n);

  proc_find_animals_safe('x'' OR ''1''=''1', v_n);
  show('T04 ATTACK FAILS on the SAFE version','rows=0','rows=' || v_n);

  BEGIN proc_find_animals_safe(NULL, v_n);
        show('T05 NULL input rejected','ORA-20006','SUCCESS');
  EXCEPTION WHEN OTHERS THEN show('T05 NULL input rejected','ORA-20006',SQLERRM); END;

  -- table and column NAMES cannot be bind variables: validate them with DBMS_ASSERT
  BEGIN v_x := DBMS_ASSERT.SIMPLE_SQL_NAME('farm_units');
        show('T06 valid object name accepted','farm_units','farm_units');
  EXCEPTION WHEN OTHERS THEN show('T06 valid object name accepted','farm_units',SQLERRM); END;
  BEGIN v_x := DBMS_ASSERT.SIMPLE_SQL_NAME('farm_units; DROP TABLE breed');
        show('T07 injected object name rejected','ORA-44003','SUCCESS');
  EXCEPTION WHEN OTHERS THEN show('T07 injected object name rejected','ORA-44003',SQLERRM); END;
END;
/





SELECT * FROM irumva_admin.farm_units;









