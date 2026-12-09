-- =============================================================================
-- Rechte der Projektrolle auf Account-Ebene
-- =============================================================================
USE ROLE ACCOUNTADMIN;

-- Warehouse nutzen und starten/stoppen
GRANT USAGE, OPERATE ON WAREHOUSE NHANES_WH TO ROLE NHANES_ROLE;

-- GitHub-Zugriff für Workspaces und dbt Projects
GRANT USAGE ON INTEGRATION GIT_OAUTH_INT TO ROLE NHANES_ROLE;

-- Tasks ausführen (wöchentliches Laden und dbt build)
GRANT EXECUTE TASK ON ACCOUNT TO ROLE NHANES_ROLE;

-- Grants anschauen
-- SHOW GRANTS TO ROLE NHANES_ROLE;