# Phase VII: Innovation Component

**Project:** Livestock Production and Productivity Analysis System
**Student:** Irumva Amani (29765)
**Database:** tue_29765_irumva_livestock_db

## What is this?
This folder contains the innovation component for Phase VII. To make the raw database tables easier to use, I created a reporting layer consisting of four views, one function, and one procedure.

## What is inside?
*   **`08_innovation_dashboard.sql`**: The main source code file. Running this script creates all the innovation objects.
*   **`08b_innovation_tests.sql`**: The test script used to prove the objects work and generate the screenshots.

## The Innovation Objects:
1.  **`v_farm_dashboard`**: A view showing daily milk production, feed usage, and feed efficiency per farm.
2.  **`v_health_alerts`**: A view that automatically flags animals that are overdue for veterinary treatment.
3.  **`fn_animal_productivity_rank`**: A function that compares an animal's milk yield to the global farm average and returns a text label (Excellent, Good, Poor).
4.  **`v_production_trend`**: A view showing a 14-day history of milk and feed.
5.  **`proc_generate_daily_brief`**: A procedure that prints a 6-line summary report to the screen for the farm manager.

## How to run:
1. Connect to the database as `irumva_admin` in SQL Developer.
2. Open `08_innovation_dashboard.sql`, press Ctrl+A to select all, and press F5 to compile.
3. Open `08b_innovation_tests.sql`, press Ctrl+A, and press F5 to see the results.

## Evidence
Screenshots of the successful tests can be found in the main `/screenshots/` folder of this repository.
