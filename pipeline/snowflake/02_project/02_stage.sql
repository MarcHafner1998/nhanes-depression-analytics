-- =============================================================================
-- Dateiformat und Stage
-- Die Stage zeigt auf den Ordner landing/ im S3-Bucket. Der Zugriff läuft über
-- die Storage Integration, es liegen keine AWS-Schlüssel in Snowflake.
--   survey/      Erhebungsdaten (6 Dateien)
--   reference/   Dictionaries (3 Dateien)
--
-- Platzhalter vor dem Ausführen ersetzen.
-- =============================================================================
USE ROLE NHANES_ROLE;
USE WAREHOUSE NHANES_WH;
USE SCHEMA NHANES_DB.RAW;

-- CSV mit Kopfzeile; leere Felder und 'NA' werden zu NULL
CREATE OR REPLACE FILE FORMAT NHANES_DB.RAW.CSV_FF
  TYPE = CSV
  PARSE_HEADER = TRUE
  FIELD_OPTIONALLY_ENCLOSED_BY = '"'
  NULL_IF = ('', 'NA')
  EMPTY_FIELD_AS_NULL = TRUE
  ERROR_ON_COLUMN_COUNT_MISMATCH = FALSE;

CREATE OR REPLACE STAGE NHANES_DB.RAW.S3_LANDING
  URL = 's3://<BUCKET_NAME>/landing/'
  STORAGE_INTEGRATION = NHANES_S3_INT
  FILE_FORMAT = NHANES_DB.RAW.CSV_FF;

-- Kontrolle: 9 Dateien erwartet
LIST @NHANES_DB.RAW.S3_LANDING;