# Snowflake

Einrichtung von Account, Rechten, RAW-Layer und wöchentlichem Laden.
Die Transformation mit dbt liegt im Unterordner [dbt](dbt/).

## Ablauf

```mermaid
flowchart LR
    S3[(S3<br/>landing/)] -->|Stage S3_LANDING| LOAD[LOAD_RAW<br/>COPY INTO]
    LOAD --> RAW[(RAW<br/>9 Tabellen)]
    RAW --> DBT[dbt build]
    DBT --> ANA[(ANALYTICS<br/>Sternschema)]
    ANA --> PBI[Power BI]
    TASK[T_LOAD_RAW<br/>montags 06:00] -.-> LOAD
    TASK2[T_DBT_BUILD<br/>danach] -.-> DBT
```

## Ausführungsreihenfolge

Die Skripte werden einmalig in der Reihenfolge der Ordner und Dateinummern ausgeführt.
Alle Skripte lassen sich gefahrlos wiederholen: Bestehende Objekte und Daten bleiben erhalten.

| Ordner | Rolle | Datei | Inhalt |
|---|---|---|---|
| `00_bootstrap` | ACCOUNTADMIN | `01_git_integration.sql` | Verbindung zu GitHub über die Snowflake GitHub App (OAuth) |
| `01_admin` | ACCOUNTADMIN | `01_roles.sql` | Projektrolle `NHANES_ROLE` |
| | | `02_warehouse.sql` | Warehouse `NHANES_WH` |
| | | `03_resource_monitor.sql` | Kostenlimit `NHANES_RM` |
| | | `04_database.sql` | Datenbank `NHANES_DB` |
| | | `05_grants.sql` | Rechte der Projektrolle auf Account-Ebene |
| | | `06_storage_integration.sql` | Lesezugriff auf S3 |
| `02_project` | NHANES_ROLE | `01_schemas.sql` | Schemas `RAW`, `DEV`, `ANALYTICS`, `ORCHESTRATION` |
| | | `02_stage.sql` | Dateiformat und Stage auf den S3-Ordner `landing/` |
| | | `03_raw_tables.sql` | 9 RAW-Tabellen, Spalten aus den CSV-Kopfzeilen |
| | | `04_load_procedure.sql` | Prozedur `LOAD_RAW`: lädt alle Tabellen in einer Transaktion neu |
| | | `05_task.sql` | Task `T_LOAD_RAW`: startet das Laden wöchentlich |
| | | `06_dbt_task.sql` | Task `T_DBT_BUILD`: baut das Sternschema direkt nach dem Laden |

## Rollen

| Rolle | Zweck |
|---|---|
| `ACCOUNTADMIN` | nur für die Einrichtung in `00_bootstrap` und `01_admin` |
| `NHANES_ROLE` | besitzt alle Projektobjekte: Laden, dbt, Tasks |

## Schemas

| Schema | Inhalt | Erzeugt durch |
|---|---|---|
| `RAW` | Rohdaten aus S3, unverändert, mit Herkunftsspalten `_SOURCE_FILE` und `_LOADED_AT` | `LOAD_RAW` |
| `DEV` | dbt-Entwicklung (target `dev`) | dbt |
| `ANALYTICS` | dbt-Produktion (target `prod`), Quelle für Power BI | dbt |
| `ORCHESTRATION` | Prozedur, Tasks und das bereitgestellte dbt-Projekt | Skripte, Deploy |

## Kosten

| Maßnahme | Wirkung |
|---|---|
| Warehouse X-Small, Generation 1, ein Cluster | kleinste und günstigste Ausführung |
| `AUTO_SUSPEND = 60` | läuft nur während Abfragen und eine Minute danach |
| Keine Query Acceleration | keine Zusatzkosten bei großen Abfragen |
| Timeouts (10 Min. Abfrage, 5 Min. Warteschlange) | hängende Abfragen verbrauchen keine Credits |
| Resource Monitor: 2 Credits pro Monat | Warnung bei 50 % und 80 %, Stopp bei 100 % |
| Transiente Datenbank ohne Time Travel | keine Speicherkosten für Verlauf und Fail-safe |
| Wöchentlicher Task statt Dauerbetrieb | wenige Minuten Laufzeit pro Woche |

## Platzhalter

Konto-spezifische Werte stehen nicht im Repository:

| Platzhalter | Datei |
|---|---|
| `<AWS_ACCOUNT_ID>`, `<ROLE_NAME>` | `01_admin/06_storage_integration.sql` |
| `<BUCKET_NAME>` | `01_admin/06_storage_integration.sql`, `02_project/02_stage.sql` |

Vor dem Ausführen durch die eigenen Werte ersetzen.
Die Werte für die AWS-Seite liefert `DESC INTEGRATION NHANES_S3_INT;` (siehe [pipeline/aws](../aws/)).

## Kontrolle

```sql
USE ROLE NHANES_ROLE;

LIST @NHANES_DB.RAW.S3_LANDING;                        -- 9 Dateien
SHOW TASKS IN SCHEMA NHANES_DB.ORCHESTRATION;          -- T_LOAD_RAW: started
CALL NHANES_DB.ORCHESTRATION.LOAD_RAW();               -- manuelles Laden
```