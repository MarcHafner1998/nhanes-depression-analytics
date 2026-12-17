-- =============================================================================
-- dbt-Task T_DBT_BUILD
-- Baut das Sternschema direkt nach dem wöchentlichen Laden der Rohdaten neu
-- (dbt build --target prod: Modelle und Tests in ANALYTICS).
-- =============================================================================
USE ROLE NHANES_ROLE;
USE WAREHOUSE NHANES_WH;
USE SCHEMA NHANES_DB.ORCHESTRATION;

ALTER TASK IF EXISTS NHANES_DB.ORCHESTRATION.T_LOAD_RAW SUSPEND;

CREATE OR ALTER TASK NHANES_DB.ORCHESTRATION.T_DBT_BUILD
  WAREHOUSE = NHANES_WH
  USER_TASK_TIMEOUT_MS = 900000                      -- Abbruch nach 15 Minuten
  AFTER NHANES_DB.ORCHESTRATION.T_LOAD_RAW
AS
  EXECUTE DBT PROJECT NHANES_DB.ORCHESTRATION.NHANES_DBT ARGS = 'build --target prod';

ALTER TASK NHANES_DB.ORCHESTRATION.T_DBT_BUILD RESUME;
ALTER TASK NHANES_DB.ORCHESTRATION.T_LOAD_RAW RESUME;

-- Kontrolle: beide Tasks "started"
SHOW TASKS IN SCHEMA NHANES_DB.ORCHESTRATION;