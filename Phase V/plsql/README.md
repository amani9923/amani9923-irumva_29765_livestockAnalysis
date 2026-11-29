 Phase V — PL/SQL Development

Name: Irumva Amani  
Student ID: 29765  
Group: B  
Project: Livestock Production and Productivity Analysis System  
Course: INSY 8311 – Database Development with PL/SQL  
Instructor: Eric Maniraguha  
Database (PDB):tue_29765_irumva_livestock_db



 A. Project context

This phase adds the business logic of the system on the Phase IV tables: `farm_units`, `breed`, `veterinarian`, `livestock_registry`, `production_log`, `health_interventions`, `breeding_log` and `feed_consumption`. The data was loaded from the global cattle milk yield dataset (862 animals).

 B. Requirements coverage

| Component | Required | What I build |
|---|---|---|
| Procedures | 3–5 | `proc_log_daily_yield` (IN), `proc_add_health_intervention` (IN, OUT), `proc_register_animal` (IN, IN OUT), `proc_move_animals` (IN, OUT) |
| Functions | 3–5 | `fn_get_feed_efficiency` (calculate), `fn_is_valid_yield` (validate), `fn_get_animal_age_months` (lookup and calculate), `fn_get_breed_id` (lookup) |
| Package | 1 | `pkg_livestock_mgmt` (public subprograms, constants, and one private helper) |
| Explicit cursor | 1 | `cur_health_report` with `BULK COLLECT` and `FORALL` |
| Window functions | 3–5 | `RANK`, `LAG`, running `SUM`, `NTILE` |
| Exception handling | Every subprogram | Predefined and user-defined exceptions with clear messages |
| Transactions | Where needed | `SAVEPOINT`, `ROLLBACK TO`, and a rollback proof |

 C. Folder structure in this repository

| Folder | Contents |
|---|---|
| `plsql/README.md` | This document |
| `plsql/procedures/` | One numbered script per procedure |
| `plsql/functions/` | One numbered script per function |
| `plsql/packages/` | Package specification and body |
| `plsql/analytics/` | Window-function queries, each with its business question |
| `tests/` | Test scripts and recorded results |
| `screenshots/` | Evidence of every test, showing the PDB name |

Every script starts with a comment header containing my name, student ID, group and project name.



 D. Design questions

 1. Which business problem does each procedure and function solve, and why should that logic live in the database?

| Subprogram | Business problem it solves | Why it lives in the database |
|---|---|---|
| `proc_log_daily_yield` | Record one animal's milk yield for a day, rejecting impossible values and duplicates | Every program that writes yields (web form, mobile app, import script) must apply the same rules |
| `proc_add_health_intervention` | Record a treatment for an animal and return the new record's ID (OUT parameter) | The animal, vet and date rules stay in one place |
| `proc_register_animal` | Add a new animal with a standardised tag (IN OUT parameter cleans the tag) | Prevents inconsistent tags such as lowercase letters or extra spaces |
| `proc_move_animals` | Move all animals from one farm unit to another and report how many moved (OUT parameter) | It changes many rows and must succeed or fail as one unit; it is also faster next to the data |
| `fn_get_feed_efficiency` | Calculate litres of milk per kg of feed for a farm unit | One agreed formula, reused by reports, views and procedures |
| `fn_is_valid_yield` | Validate that a milk yield is within a realistic range | The same rule is used by inserts, imports and reports |
| `fn_get_animal_age_months` | Look up an animal's birth date and calculate its age | The age is always calculated from the current date, never stored out of date |
| `fn_get_breed_id` | Look up a breed's ID from its name | Removes repeated lookup code from every caller |

Logic in the database is enforced no matter which application connects, is written and tested once, and avoids sending many rows over the network to be processed elsewhere.

 2. How will the code keep working if a column's data type or size changes?

Variables and parameters are anchored with `%TYPE` (for example `v_tag livestock_registry.tag_id%TYPE`), and whole rows use `%ROWTYPE`. If a column grows from `VARCHAR2(20)` to `VARCHAR2(30)`, the variable takes the new definition automatically. Oracle marks dependent objects INVALID after the change and recompiles them on the next call, so no code edits are needed.

 3. Which values might change in the future, and how are they kept out of the code?

The minimum and maximum daily milk yield, the user-defined error codes (-20001 and so on), and the default dosage unit may change. They are declared once as named constants in the package specification, for example c_min_yield and c_max_yield. When a business rule changes, one line is edited instead of searching through many procedures.

 4. Which Oracle errors can each subprogram raise, and how are they turned into clear messages?

| Oracle error | Cause | Message the user sees |
|---|---|---|
| `NO_DATA_FOUND` | The animal, breed or unit does not exist | "Animal <tag> was not found." |
| `DUP_VAL_ON_INDEX` (ORA-00001) | Duplicate tag, or a second log for the same cow and date | "This record already exists." |
| ORA-02291 | Parent row missing (unit, breed or vet) | "The referenced record does not exist." |
| ORA-02290 | Check constraint violated (for example a negative yield) | "Yield must be a positive number." |
| `VALUE_ERROR` | Wrong data type or a value that is too long | "A value is invalid or too long." |
| `e_invalid_yield` (user-defined) | Yield outside the allowed range | "Yield must be between <min> and <max> litres." |

Every subprogram has an `EXCEPTION` section that catches these and re-raises them with `RAISE_APPLICATION_ERROR(-20001 ... -20009, 'clear message')`, so the caller never sees a raw Oracle error.

5. Where should each COMMIT happen, and why?

COMMIT happens in the **calling program**, not inside the procedures. A business task may need several steps, for example moving animals and then updating a record. If a procedure committed after step one and step two failed, the data would be left half-changed. By committing only in the caller, the whole task succeeds or fails as one unit (atomicity). Procedures use `SAVEPOINT` and `ROLLBACK TO` so a failure part-way leaves the data unchanged. The one exception is audit logging, which uses an autonomous transaction (Phase VI) so a log entry is saved even when the main action is rolled back.

 6. What does each window-function result tell the business, and what decision follows?

| Analysis | What it tells the business | Decision |
|---|---|---|
| RANK() OVER (PARTITION BY breed ORDER BY average yield DESC) | The top and bottom milk producers within each breed | Choose animals to keep for breeding, and review the lowest producers |
| LAG(milk_yield) OVER (PARTITION BY tag_id ORDER BY log_date) | The day-to-day change in each cow's yield | A sharp drop signals a health or feeding problem, so a vet or nutritionist can check that animal |
| SUM(milk_yield) OVER (PARTITION BY unit_id ORDER BY log_date) | The running total of milk per farm unit | Track production against monthly targets and spot slow units |
| NTILE(4) OVER (ORDER BY feed efficiency) | Which quarter each farm unit falls into for feed efficiency | Adjust feeding plans in the least efficient quarter |

 7. How will I prove that every object compiled without errors?

After each CREATE, I run SHOW ERRORS. At the end I run:

--sql
SELECT object_name, object_type, status
FROM   user_objects
WHERE  object_type IN ('PROCEDURE','FUNCTION','PACKAGE','PACKAGE BODY');

SELECT * FROM user_errors;
```

Every object must show `VALID` and `user_errors` must return no rows. If something is INVALID, `user_errors` shows the line and the message; I fix the code and recompile. Screenshots are saved in `screenshots/`.

 8. What naming convention will I use, and why does it matter?

| Object | Pattern | Example |
|---|---|---|
| Procedure | `proc_<verb>_<noun>` | `proc_log_daily_yield` |
| Function | `fn_<verb>_<noun>` | `fn_get_feed_efficiency` |
| Package | `pkg_<area>` | `pkg_livestock_mgmt` |
| Cursor | `cur_<purpose>` | `cur_health_report` |
| Exception | `e_<problem>` | `e_invalid_yield` |
| Parameter | `p_<name>` | `p_tag_id` |
| Variable | `v_<name>` | `v_count` |
| Constant | `c_<name>` | `c_max_yield` |

A convention makes the code readable, shows an object's kind at a glance, and prevents clashes between variables and column names (a variable named `tag_id` would be confused with the column `tag_id`, but `v_tag_id` and `p_tag_id` are not). Cursors use `cur_` and constants use `c_` so the two never share a prefix.

---

## E. Testing approach

Every procedure and function is tested with normal inputs, edge cases on the business-rule boundaries, and invalid inputs. Each test is recorded in the table below with the expected and actual result, and a screenshot showing the PDB name.

| Test ID | Subprogram | Type (normal / edge / invalid) | Input | Expected result | Actual result | Pass/Fail | Screenshot |
|---|---|---|---|---|---|---|---|
| T01 | | | | | | | |

A rollback proof shows that a transaction which fails part-way leaves the data unchanged: row counts are taken before, the failing operation is run, and the counts are taken again and must be equal.
