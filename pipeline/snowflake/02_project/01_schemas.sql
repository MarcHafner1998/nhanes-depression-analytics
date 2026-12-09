-- =============================================================================
-- Schemas
-- Alle Schemas gehören der Projektrolle, damit dbt und Tasks darin arbeiten können.
--   RAW            Rohdaten aus S3, unverändert
--   DEV            dbt-Entwicklung (target dev)
--   ANALYTICS      dbt-Produktion (target prod), Quelle für Power BI
--   ORCHESTRATION  Prozeduren, Tasks und dbt-Projekt
-- =============================================================================
USE ROLE NHANES_ROLE;
USE WAREHOUSE NHANES_WH;
USE DATABASE NHANES_DB;

CREATE SCHEMA IF NOT EXISTS NHANES_DB.RAW           COMMENT = 'Rohdaten aus S3';
CREATE SCHEMA IF NOT EXISTS NHANES_DB.DEV           COMMENT = 'dbt-Entwicklung';
CREATE SCHEMA IF NOT EXISTS NHANES_DB.ANALYTICS     COMMENT = 'dbt-Produktion, Quelle für Power BI';
CREATE SCHEMA IF NOT EXISTS NHANES_DB.ORCHESTRATION COMMENT = 'Prozeduren und Tasks';