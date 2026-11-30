/*
Name: Irumva Amani
Student ID: 29765
Group: B
Project: Livestock Production and Productivity Analysis System
Script: 04b_simple_triggers.sql
Purpose: Simple statement-level triggers that block INSERT, UPDATE and
         DELETE on weekdays and public holidays.
*/
CREATE OR REPLACE TRIGGER trg_farm_units_rule
BEFORE INSERT OR UPDATE OR DELETE ON farm_units
BEGIN
  proc_enforce_rule('FARM_UNITS',
    CASE WHEN INSERTING THEN 'INSERT' WHEN UPDATING THEN 'UPDATE' ELSE 'DELETE' END);
END trg_farm_units_rule;
/
CREATE OR REPLACE TRIGGER trg_breed_rule
BEFORE INSERT OR UPDATE OR DELETE ON breed
BEGIN
  proc_enforce_rule('BREED',
    CASE WHEN INSERTING THEN 'INSERT' WHEN UPDATING THEN 'UPDATE' ELSE 'DELETE' END);
END trg_breed_rule;
/
CREATE OR REPLACE TRIGGER trg_veterinarian_rule
BEFORE INSERT OR UPDATE OR DELETE ON veterinarian
BEGIN
  proc_enforce_rule('VETERINARIAN',
    CASE WHEN INSERTING THEN 'INSERT' WHEN UPDATING THEN 'UPDATE' ELSE 'DELETE' END);
END trg_veterinarian_rule;
/
CREATE OR REPLACE TRIGGER trg_livestock_registry_rule
BEFORE INSERT OR UPDATE OR DELETE ON livestock_registry
BEGIN
  proc_enforce_rule('LIVESTOCK_REGISTRY',
    CASE WHEN INSERTING THEN 'INSERT' WHEN UPDATING THEN 'UPDATE' ELSE 'DELETE' END);
END trg_livestock_registry_rule;
/
CREATE OR REPLACE TRIGGER trg_health_interventions_rule
BEFORE INSERT OR UPDATE OR DELETE ON health_interventions
BEGIN
  proc_enforce_rule('HEALTH_INTERVENTIONS',
    CASE WHEN INSERTING THEN 'INSERT' WHEN UPDATING THEN 'UPDATE' ELSE 'DELETE' END);
END trg_health_interventions_rule;
/
CREATE OR REPLACE TRIGGER trg_breeding_log_rule
BEFORE INSERT OR UPDATE OR DELETE ON breeding_log
BEGIN
  proc_enforce_rule('BREEDING_LOG',
    CASE WHEN INSERTING THEN 'INSERT' WHEN UPDATING THEN 'UPDATE' ELSE 'DELETE' END);
END trg_breeding_log_rule;
/
CREATE OR REPLACE TRIGGER trg_feed_consumption_rule
BEFORE INSERT OR UPDATE OR DELETE ON feed_consumption
BEGIN
  proc_enforce_rule('FEED_CONSUMPTION',
    CASE WHEN INSERTING THEN 'INSERT' WHEN UPDATING THEN 'UPDATE' ELSE 'DELETE' END);
END trg_feed_consumption_rule;
/
SHOW ERRORS
