-- =============================================================================
-- Kostenlimit: 2 Credits pro Monat (ca. 2 Stunden X-Small)
-- Warnung bei 50 % und 80 %. Bei 100 % wird das Warehouse angehalten, laufende Abfragen
-- dürfen noch fertig werden. Bei 110 % werden auch laufende Abfragen sofort abgebrochen.
-- Hinweis: Erneutes Ausführen setzt den Verbrauchszähler des laufenden Monats zurück.
-- =============================================================================
USE ROLE ACCOUNTADMIN;

CREATE OR REPLACE RESOURCE MONITOR NHANES_RM
  WITH CREDIT_QUOTA = 2
  FREQUENCY = MONTHLY
  START_TIMESTAMP = IMMEDIATELY
  TRIGGERS ON 50  PERCENT DO NOTIFY
           ON 80  PERCENT DO NOTIFY
           ON 100 PERCENT DO SUSPEND
           ON 110 PERCENT DO SUSPEND_IMMEDIATE;

ALTER WAREHOUSE NHANES_WH SET RESOURCE_MONITOR = NHANES_RM;