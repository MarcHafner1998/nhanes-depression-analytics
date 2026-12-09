-- =============================================================================
-- Projektrolle
-- NHANES_ROLE besitzt alle Projektobjekte. Sie hängt unter SYSADMIN,
-- damit Administratoren weiterhin Zugriff haben.
-- =============================================================================
USE ROLE ACCOUNTADMIN;

CREATE ROLE IF NOT EXISTS NHANES_ROLE
  COMMENT = 'Projektrolle: Laden, Transformation, Orchestrierung';

GRANT ROLE NHANES_ROLE TO ROLE SYSADMIN;

-- Rolle dem aktuellen Benutzer geben und als Standard setzen
SET BENUTZER = CURRENT_USER();

GRANT ROLE NHANES_ROLE TO USER IDENTIFIER($BENUTZER);

ALTER USER IDENTIFIER($BENUTZER) SET
  DEFAULT_ROLE = NHANES_ROLE
  DEFAULT_WAREHOUSE = NHANES_WH;