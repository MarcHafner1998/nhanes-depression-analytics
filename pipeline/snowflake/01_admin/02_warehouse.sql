-- =============================================================================
-- Warehouse
-- Kleinste Größe, Generation 1, ein Cluster, ohne Query Acceleration.
-- Pausiert nach 60 Sekunden ohne Abfrage, startet bei Bedarf selbst.
-- Timeouts verhindern, dass hängende Abfragen Credits verbrauchen.
-- =============================================================================
USE ROLE ACCOUNTADMIN;

CREATE WAREHOUSE IF NOT EXISTS NHANES_WH
  WAREHOUSE_SIZE = XSMALL
  GENERATION = '1'
  INITIALLY_SUSPENDED = TRUE
  COMMENT = 'Warehouse für Laden, dbt und Power BI';

-- Einstellungen auch auf ein bestehendes Warehouse anwenden
ALTER WAREHOUSE NHANES_WH SET
  WAREHOUSE_SIZE = XSMALL
  AUTO_SUSPEND = 60
  AUTO_RESUME = TRUE
  MAX_CLUSTER_COUNT = 1
  ENABLE_QUERY_ACCELERATION = FALSE
  STATEMENT_TIMEOUT_IN_SECONDS = 600              -- Abfrage nach 10 Minuten abbrechen
  STATEMENT_QUEUED_TIMEOUT_IN_SECONDS = 300;      -- nach 5 Minuten Warteschlange abbrechen