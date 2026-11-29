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
