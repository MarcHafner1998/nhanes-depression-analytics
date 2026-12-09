-- =============================================================================
-- Git-Integration: Snowflake <-> GitHub
-- Einmalig als ACCOUNTADMIN ausführen, vor allen anderen Skripten.
-- Anmeldung über die Snowflake GitHub App (OAuth): kein Token in Snowflake oder Git.
-- =============================================================================
USE ROLE ACCOUNTADMIN;

CREATE OR REPLACE API INTEGRATION GIT_OAUTH_INT
  API_PROVIDER = git_https_api
  API_ALLOWED_PREFIXES = ('https://github.com/MarcHafner1998')
  API_USER_AUTHENTICATION = (TYPE = snowflake_github_app)
  ENABLED = TRUE
  COMMENT = 'GitHub-Zugriff für Workspaces und dbt Projects';