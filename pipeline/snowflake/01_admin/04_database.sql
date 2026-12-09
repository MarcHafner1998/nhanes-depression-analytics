-- =============================================================================
-- Datenbank
-- Transient und ohne Time Travel: keine Speicherkosten für Fail-safe und Verlauf.
-- Die Daten lassen sich jederzeit aus S3 neu laden.
-- =============================================================================
USE ROLE ACCOUNTADMIN;

CREATE TRANSIENT DATABASE IF NOT EXISTS NHANES_DB
  DATA_RETENTION_TIME_IN_DAYS = 0
  COMMENT = 'NHANES PHQ-9 Analyse';

-- Die Projektrolle besitzt die Datenbank und legt die Schemas selbst an
GRANT OWNERSHIP ON DATABASE NHANES_DB TO ROLE NHANES_ROLE COPY CURRENT GRANTS;