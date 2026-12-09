-- =============================================================================
-- Wöchentlicher Ladetask T_LOAD_RAW
-- Startet montags um 06:00 Uhr (Berlin) die Ladeprozedur LOAD_RAW.
-- Ein Task lässt sich nur im pausierten Zustand ändern, daher erst SUSPEND,
-- dann ändern, dann wieder RESUME.
-- =============================================================================
USE ROLE NHANES_ROLE;
USE WAREHOUSE NHANES_WH;
USE SCHEMA NHANES_DB.ORCHESTRATION;

ALTER TASK IF EXISTS NHANES_DB.ORCHESTRATION.T_LOAD_RAW SUSPEND;

CREATE OR ALTER TASK NHANES_DB.ORCHESTRATION.T_LOAD_RAW
  WAREHOUSE = NHANES_WH
  SCHEDULE = 'USING CRON 0 6 * * 1 Europe/Berlin'   -- montags 06:00 Uhr
  USER_TASK_TIMEOUT_MS = 600000                      -- Abbruch nach 10 Minuten
  SUSPEND_TASK_AFTER_NUM_FAILURES = 3                -- nach 3 Fehlschlägen pausieren
AS
  CALL NHANES_DB.ORCHESTRATION.LOAD_RAW();

ALTER TASK NHANES_DB.ORCHESTRATION.T_LOAD_RAW RESUME;