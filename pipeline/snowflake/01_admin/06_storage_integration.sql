-- =============================================================================
-- Zugriff auf S3 (nur Ordner landing/)
-- IF NOT EXISTS ist hier wichtig: Ein OR REPLACE erzeugt eine neue External ID,
-- danach passt die Vertrauensrichtlinie der IAM-Rolle in AWS nicht mehr.
-- Das ALTER ändert nur die erlaubten Orte, die External ID bleibt gleich.
--
-- Platzhalter vor dem Ausführen ersetzen.
-- Danach liefert DESC INTEGRATION die Werte für die AWS-Seite (siehe pipeline/aws).
-- =============================================================================
USE ROLE ACCOUNTADMIN;

CREATE STORAGE INTEGRATION IF NOT EXISTS NHANES_S3_INT
  TYPE = EXTERNAL_STAGE
  STORAGE_PROVIDER = 'S3'
  ENABLED = TRUE
  STORAGE_AWS_ROLE_ARN = 'arn:aws:iam::<AWS_ACCOUNT_ID>:role/<ROLE_NAME>'
  STORAGE_ALLOWED_LOCATIONS = ('s3://<BUCKET_NAME>/landing/')
  COMMENT = 'Lesezugriff auf die NHANES Landing Zone';

GRANT USAGE ON INTEGRATION NHANES_S3_INT TO ROLE NHANES_ROLE;

-- STORAGE_AWS_IAM_USER_ARN und STORAGE_AWS_EXTERNAL_ID für die AWS-Vertrauensrichtlinie
DESC INTEGRATION NHANES_S3_INT;