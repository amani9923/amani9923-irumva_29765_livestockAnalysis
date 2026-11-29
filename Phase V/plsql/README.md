
Name: Irumva Amani 
Student ID: 29765 
Group: B
Project: Livestock Production and Productivity Analysis System


Phase V — PL/SQL Design Answers

1. Business problem solved by each subprogram, and why it lives in the database
| Subprogram | Business problem | Why in the database |
|---|---|---|
| proc_log_daily_yield | Record one animal's daily milk yield | Every application (web, mobile, import) must apply the same rules |
| proc_add_health_intervention | Record a treatment and return its new ID | The vet link and date rules stay in one place |
| proc_register_animal | Add a new animal with a standardised tag | Prevents inconsistent tags such as lowercase or spaces |
| proc_move_animals | Move all animals from one farm unit to another | Must succeed or fail as one unit; faster next to the data |
| fn_get_feed_efficiency | Litres of milk per kg of feed for a unit | One agreed formula, reused by reports and procedures |
| fn_is_valid_yield | Check that a yield is within a realistic range | Same rule for inserts, imports and reports |
| fn_get_animal_age_months | Age of an animal from its birth date | The age is always calculated from the current date |
| fn_get_breed_id | Find a breed's ID from its name | Avoids repeated lookup code in every caller |

Logic in the database is enforced no matter which program connects, is tested once, and avoids moving many rows across the network.

 2. Surviving column type or size changes
Variables and parameters use `%TYPE` (for example `livestock_registry.tag_id%TYPE`) and record variables use `%ROWTYPE`. If a column changes from VARCHAR2(20) to VARCHAR2(30), the code adapts automatically after recompilation.

 3. Values that may change, and how they are not hard-coded
The yield limits (minimum and maximum litres per day), the NO ACTION and error codes, and the default dosage unit are declared as named constants in the package specification (for example `c_max_yield`). Changing a limit means editing one line, not many.

 4. Oracle errors and user-friendly messages
| Oracle error | Cause | Message shown to the user |
|---|---|---|
| NO_DATA_FOUND | Animal or breed does not exist | "Animal <tag> was not found." |
| DUP_VAL_ON_INDEX (ORA-00001) | Duplicate tag or duplicate log for the same cow and date | "This record already exists." |
| ORA-02291 (FK parent missing) | Unit, breed or vet does not exist | "The referenced record does not exist." |
| ORA-02290 (check violated) | Negative yield | "Yield must be a positive number." |
| VALUE_ERROR | Wrong data type or oversized value | "A value is invalid or too long." |
| User-defined e_invalid_yield | Yield outside the allowed range | RAISE_APPLICATION_ERROR(-20001, ...) |
Each subprogram catches these in an EXCEPTION section and re-raises them with `RAISE_APPLICATION_ERROR`.

 5. Where COMMIT happens
Procedures do **not** commit. The calling program commits, because it knows whether the whole task succeeded. This allows several procedures to run as one transaction. The exception is the bulk-processing demo, where the test script issues the COMMIT or ROLLBACK itself.

 6. What each window function tells the business
| Analysis | Meaning | Decision |
|---|---|---|
| RANK of cows by average yield within each breed | Top and bottom producers | Keep or cull animals, select breeding stock |
| LAG for day-to-day yield change | Sudden drops in production | Check health or feed for that animal |
| Running SUM of milk per farm unit | Cumulative production over time | Track progress against monthly targets |
| NTILE(4) quartiles of feed efficiency | Efficient vs wasteful units | Adjust feeding plans |

 7. Proof that every object compiled
After each CREATE, run `SHOW ERRORS`. At the end, run `SELECT object_name, object_type, status FROM user_objects WHERE object_type IN ('PROCEDURE','FUNCTION','PACKAGE','PACKAGE BODY')` (all must be VALID) and `SELECT * FROM user_errors` (must return no rows). Screenshots are in `screenshots/`.

 8. Naming convention
| Object | Pattern | Example |
|---|---|---|
| Procedure | `proc_<verb>_<noun>` | proc_log_daily_yield |
| Function | `fn_<verb>_<noun>` | fn_get_feed_efficiency |
| Package | `pkg_<area>` | pkg_livestock_mgmt |
| Cursor | `cur_<purpose>` | cur_health_report |
| Exception | `e_<problem>` | e_invalid_yield |
| Parameter | `p_<name>` | p_tag_id |
| Variable | `v_<name>` | v_count |
| Constant | `c_<name>` | c_max_yield |
A convention makes code readable, makes a name's type obvious at a glance, and avoids clashes between variables and column names.
