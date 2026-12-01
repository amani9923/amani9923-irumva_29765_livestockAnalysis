# amani9923-irumva_29765_LIVESTOCK PRODUCTION AND PRODUCTIVITY MANAGEMENT SYSTEM
## Phase II — Data Sourcing, Normalization and Logical Design

* **Raw Data:** [data/raw/global_cattle_milk_yield_prediction_dataset.csv](data/raw/global_cattle_milk_yield_prediction_dataset.csv)
* **Dataset Card:** [data/dataset_card.md](data/dataset_card.md)
* **Normalization Document:** [docs/design/phase II/normalization.md](<docs/design/phase II/normalization.md>)
* **Logical ERD:** [docs/design/phase II/ERD.png](<docs/design/phase II/ERD.png>)
* **Data Dictionary:** [docs/design/phase II/data_dictionary.md](<docs/design/phase II/data_dictionary.md>)

Phase III

## Phase III — Database (PDB) Creation

**SQL Scripts (database/setup/):**
* [01_create_pdb.sql](database/setup/01_create_pdb.sql)
* [02_create_user.sql](database/setup/02_create_user.sql)
* [03_tablespaces.sql](database/setup/03_tablespaces.sql)
* [04_archive_log.sql](database/setup/04_archive_log.sql)
* [05_verify.sql](database/setup/05_verify.sql)

**Evidence Screenshots:**
* [PDB Creation Proof](database/Screenshot/01_create_pdb.PNG)
* [User Creation Proof](database/Screenshot/02_creater_user.png)
* [Tablespace Creation Proof](database/Screenshot/Q3_tablespace_creation.png)
* [Archive Log Mode Proof](database/Screenshot/04_archive_log.png)
* [Verification Output](database/Screenshot/05_verify.png)



## Phase IV — Tables, Data Loading and Validation

**Design (docs/phase IV/ and database/PHASE IV/):**
- Final ERD: [Final ERD.png](database/PHASE%20IV/Final%20ERD.png)
- Data Dictionary (tables, 3NF justification, foreign-key decision table): [data_dictionary.md](docs/phase%20IV/data_dictionary.md)

**DDL scripts (database/PHASE IV/DDL/):**
- [01_create_tables.sql](database/PHASE%20IV/DDL/01_create_tables.sql)
- [02_constraints.sql](database/PHASE%20IV/DDL/02_constraints.sql)
- [03_indexes.sql](database/PHASE%20IV/DDL/03_indexes.sql)
- [04_views.sql](database/PHASE%20IV/DDL/04_views.sql)

**DML scripts (database/PHASE IV/DML/):**
- [05_staging_load.sql](database/PHASE%20IV/DML/05_staging_load.sql)
- [06_clean.sql](database/PHASE%20IV/DML/06_clean.sql)
- [07_load_tables.sql](database/PHASE%20IV/DML/07_load_tables.sql)

**Test scripts (database/PHASE IV/tests/):**
- [08_constraint_tests.sql](database/PHASE%20IV/%20tests/08_constraint_tests.sql)
- [09_cascade_tests.sql](database/PHASE%20IV/%20tests/09_cascade_tests.sql)
- [10_validation.sql](database/PHASE%20IV/%20tests/10_validation.sql)




**Evidence Screenshots (docs/phase IV/screenshot/):**
- [01 Create Tables](docs/phase%20IV/screenshot/01_create_tables.png)
- [03 Indexes](docs/phase%20IV/screenshot/03_indexes.png)
- [04 Views](docs/phase%20IV/screenshot/04_view.png)
- [05 Staging Load](docs/phase%20IV/screenshot/05_staging_laod.png)

- [06 Clean](docs/phase%20IV/screenshot/06_clean.png)
- [07 Load Tables](docs/phase%20IV/screenshot/07_load_tables.png)
- [08 Constraint Tests](docs/phase%20IV/screenshot/08_contrast_test.png)
- [09 Referential Actions Proof](docs/phase%20IV/screenshot/09_proof.png)
- [10 Validation Proof](docs/phase%20IV/screenshot/10%20proof.png)




## Phase V — PL/SQL Development

- **Design Answers:** [plsql/README.md](Phase%20V/plsql/README.md)

**Package (Phase V/plsql/packages/):**

- [01_pkg_livestock_mgmt_spec.sql](Phase%20V/plsql/packages/01_pkg_livestock_mgmt_spec.sql)
- [02_pkg_livestock_mgmt_body.sql](Phase%20V/plsql/packages/02_pkg_livestock_mgmt_body.sql)

**Procedures (Phase V/plsql/procedures/):**

- [02_proc_log_daily_yield.sql](Phase%20V/plsql/procedures/02_proc_log_daily_yield.sql)
- [03_proc_add_health_intervention.sql](Phase%20V/plsql/procedures/03_proc_add_health_intervention.sql)
- [04_proc_register_animal.sql](Phase%20V/plsql/procedures/04_proc_register_animal.sql)
- [05_proc_move_animals.sql](Phase%20V/plsql/procedures/05_proc_move_animals.sql)

**Functions (Phase V/plsql/functions/):**

- [01_fn_get_feed_efficiency.sql](Phase%20V/plsql/functions/01_fn_get_feed_efficiency.sql)
- [02_fn_is_valid_yield.sql](Phase%20V/plsql/functions/02_fn_is_valid_yield.sql)
- [03_fn_get_animal_age_months.sql](Phase%20V/plsql/functions/03_fn_get_animal_age_months.sql)
- [04_fn_get_breed_id.sql](Phase%20V/plsql/functions/04_fn_get_breed_id.sql)

**Window-Function Analytics (Phase V/plsql/analytics/):**

- [01_rank_cows_by_breed.sql](Phase%20V/plsql/analytics/01_rank_cows_by_breed.sql)
- [02_lag_yield_by_breed.sql](Phase%20V/plsql/analytics/02_lag_yield_by_breed.sql)
- [03_running_total_by_unit.sql](Phase%20V/plsql/analytics/03_running_total_by_unit.sql)
- [04_ntile_feed_efficiency.sql](Phase%20V/plsql/analytics/04_ntile_feed_efficiency.sql)

**Evidence Screenshots (Phase V/Screenshot_evidence/):**

- Package: [Spec](Phase%20V/Screenshot_evidence/package/01_pkg_livestock_mgmt_spec.png) · [Body](Phase%20V/Screenshot_evidence/package/02_pkg_livestock_mgmt_body.png)
- Procedures: [proc_log_daily_yield](Phase%20V/Screenshot_evidence/procedure/2_proc_log_daily_yield_compiled.png) · [proc_add_health_intervention](Phase%20V/Screenshot_evidence/procedure/03_proc_add_health_intervention_compiled.png) · [proc_register_animal](Phase%20V/Screenshot_evidence/procedure/04_proc_register_animal_compiled.png) · [proc_move_animals](Phase%20V/Screenshot_evidence/procedure/05_proc_move_animals.png)
- Functions: [fn_is_valid_yield](Phase%20V/Screenshot_evidence/function/02_fn_is_valid_yield.png) · [fn_get_feed_efficiency](Phase%20V/Screenshot_evidence/function/06_fn_get_feed_efficiency_compiled.png.png)
- Analytics: [Rank](Phase%20V/Screenshot_evidence/analysis/01_rank_cows_by_breed_analysis.png) · [Lag](Phase%20V/Screenshot_evidence/analysis/02_lag_yield_by_breed_analy.png) · [Running total](Phase%20V/Screenshot_evidence/analysis/03_running_total_by_unitanalysis.png) · [NTILE](Phase%20V/Screenshot_evidence/analysis/04_ntile_feed_efficiencyanalysis.png)


# Phase VII — Documentation, Innovation & Presentation

This phase contains the innovation component, which includes database views, functions, and procedures designed to turn raw data into decision-ready reports.

## SQL Scripts (`Query of Innovation/`):

*   [v_farm_dashboard.sql](Query%20of%20Innovation/v_farm_dashboard.sql)
*   [v_health_alerts.sql](Query%20of%20Innovation/v_health_alerts.sql)
*   [fn_animal_productivity_rank.sql](Query%20of%20Innovation/fn_animal_productivity_rank.sql)
*   [v_production_trend.sql](Query%20of%20Innovation/Object%204:%20v_production_trend.sql)
*   [proc_generate_daily_brief.sql](Query%20of%20Innovation/Object%205:%20proc_generate_daily_brief.sql)
*   [08b_innovation_tests.sql](Query%20of%20Innovation/The%20Test%20all%20Innovation.sql)

## Evidence Screenshots (`screenshot of innovation/`):

*   [Dashboard Test Output](screenshot%20of%20innovation/7%20the%20Dashboard%20Test.png)
*   [Health Alerts Output](screenshot%20of%20innovation/v_health_alerts.png)
*   [Productivity Rank Output](screenshot%20of%20innovation/fn_animal_productivity_rank.png)
*   [Production Trend Output](screenshot%20of%20innovation/v_production_trend.png)
*   [Daily Brief Output](screenshot%20of%20innovation/Object%205%20proc_generate_daily_brief.png)
*   [Compilation Evidence](screenshot%20of%20innovation/phase7_innovation_compilation.png)










