# AWS: Landing-Zone in S3

Ablage der aufbereiteten NHANES-CSV-Dateien. Snowflake liest sie wöchentlich
aus diesem Bucket und lädt sie in `NHANES_DB.RAW`.

## Architektur

```
CSV-Dateien ──► S3: landing/<gruppe>/<tabelle>/<datei>.csv
                      │  IAM-Rolle (nur Lesen, mit External ID)
                      ▼
              Snowflake Storage Integration ──► Stage ──► COPY INTO RAW
```

Snowflake erhält **keine Zugangsschlüssel**. Der Zugriff läuft ausschließlich über eine
IAM-Rolle, die Snowflake per Trust Policy mit External ID übernehmen darf.

## Bucket

| Einstellung | Wert |
|---|---|
| Region | gleiche Region wie der Snowflake-Account |
| Öffentlicher Zugriff | vollständig blockiert |
| Object Ownership | ACLs deaktiviert |
| Verschlüsselung | SSE-S3 |
| Versionierung | aus (Daten sind reproduzierbar) |
| Bucket Policy | nur TLS-Verbindungen ([s3-bucket-policy.json](policies/s3-bucket-policy.json)) |
| Lifecycle | unvollständige Uploads nach 7 Tagen löschen ([s3-lifecycle.json](policies/s3-lifecycle.json)) |

## Ordnerstruktur im Bucket

Pro Tabelle ein Ordner mit der jeweils aktuellen Datei. Neue Daten = Datei ersetzen.

```
landing/
├── survey/                       # Erhebungsdaten
│   ├── demographics/
│   ├── medications/
│   ├── occupation/
│   ├── questionnaire/
│   ├── response/
│   └── weights/
└── reference/                    # Nachschlagetabellen
    ├── dictionary_categories/
    ├── dictionary_drug_codes/
    └── dictionary_variables/
```

## IAM

| Objekt | Name | Datei |
|---|---|---|
| Policy | `snowflake-nhanes-s3-read` (nur Lesen auf `landing/`) | [snowflake-s3-read-policy.json](policies/snowflake-s3-read-policy.json) |
| Rolle | `snowflake-nhanes-read` | Trust Policy: [snowflake-trust-policy.json](policies/snowflake-trust-policy.json) |

Platzhalter in spitzen Klammern (`<BUCKET_NAME>` usw.) werden nur in AWS durch echte Werte ersetzt.

## Einrichtung

1. Root-Konto mit MFA absichern; eigener IAM-Benutzer mit MFA für die tägliche Arbeit
2. Budget-Alarm anlegen (Zero-Spend-Budget)
3. Bucket mit den Einstellungen oben anlegen, Bucket Policy und Lifecycle-Regel setzen
4. IAM-Policy und -Rolle anlegen (External ID vorläufig `0000`)
5. In Snowflake die Storage Integration anlegen
   ([06_storage_integration.sql](../snowflake/01_admin/06_storage_integration.sql))
   und mit `DESC INTEGRATION NHANES_S3_INT` die Werte für die Trust Policy auslesen
6. Trust Policy der Rolle mit diesen Werten aktualisieren
7. CSV-Dateien hochladen, z. B. in der AWS CloudShell:
   ```bash
   aws s3 cp demographics.csv s3://<BUCKET_NAME>/landing/survey/demographics/
   ```

## Kosten

Wenige MB Speicher und vier Abrufe pro Monat: unter $0,01/Monat.
Datenübertragung zu Snowflake in derselben Region ist kostenlos.