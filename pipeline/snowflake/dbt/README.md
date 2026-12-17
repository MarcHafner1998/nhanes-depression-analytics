# dbt: Transformation

Macht aus den RAW-Tabellen ein geprüftes Sternschema für Power BI, Statistik und Machine Learning.
Das Projekt läuft direkt in Snowflake (dbt Projects on Snowflake) und wird nach dem
wöchentlichen Laden automatisch neu gebaut.

## Schichten

| Schicht | Materialisierung | Aufgabe |
|---|---|---|
| `01_staging` | View | eine View je RAW-Tabelle: Datentypen, Fehlcodes (Refused / Don't know) → NULL, Ja/Nein → TRUE/FALSE |
| `02_intermediate` | View | fachliche Berechnungen je Thema, z. B. PHQ-9-Score, Schlafdauer, Aktivität |
| `03_marts` | Tabelle | Sternschema: Fakten und Dimensionen mit lesbaren Kategorien |

```mermaid
flowchart LR
    RAW[(RAW)] --> STG[01_staging<br/>9 Views]
    STG --> INT[02_intermediate<br/>9 Views]
    INT --> DIM[dim_person<br/>dim_drug<br/>dim_cycle]
    INT --> FCT[fct_phq9_screening<br/>fct_medication]
```

## Modelle

### Staging

| Modell | Grain |
|---|---|
| `stg_demographics` | Person |
| `stg_questionnaire` | Person |
| `stg_occupation` | Person |
| `stg_response` | Person |
| `stg_weights` | Person |
| `stg_medications` | Person und Medikament |
| `stg_dictionary_variables` | Variable und Zyklus |
| `stg_dictionary_categories` | Variable, Zyklus und Code |
| `stg_dictionary_drug_codes` | Arzneimittel |

### Intermediate

| Modell | Grain | Inhalt |
|---|---|---|
| `int_population` | Person | Grundgesamtheit: 18+, Zyklen 4–10, untersucht; Gewicht und Stichprobendesign |
| `int_phq9_score` | Person | PHQ-9-Score, Schweregrad, depressive Symptome |
| `int_sleep` | Person | Schlafdauer über alle Zyklen vereinheitlicht |
| `int_physical_activity` | Person | Aktivitätsminuten pro Woche, WHO-Empfehlung |
| `int_blood_pressure` | Person | Mittelwert der Blutdruckmessungen |
| `int_social_status` | Person | Bildung, Einkommen, Beschäftigung als Kategorien |
| `int_health_profile` | Person | BMI-Kategorie, Rauchen, Vorerkrankungen |
| `int_antidepressants` | Arzneimittel | Katalog der Antidepressiva mit Wirkstoffgruppe |
| `int_medication_use` | Person und Medikament | eingenommene Medikamente, Antidepressivum ja/nein, Einnahmegrund |

### Marts

| Modell | Typ | Grain |
|---|---|---|
| `fct_phq9_screening` | Fakt | Person: PHQ-9, Gewicht, Messwerte |
| `fct_medication` | Fakt | Person und Medikament |
| `dim_person` | Dimension | Person: Merkmale als Kategorien |
| `dim_drug` | Dimension | Arzneimittel mit Klassen |
| `dim_cycle` | Dimension | Erhebungszyklus |

Das Datenmodell ist in [docs/data_model.md](../../../docs/data_model.md) beschrieben,
die Kennzahlen in [docs/metrics.md](../../../docs/metrics.md).

## Tests

Getestet wird nur das Wichtigste:

- `unique` und `not_null` auf allen Schlüsseln
- `relationships` zwischen Fakten und Dimensionen
- `accepted_values` für feste Kategorien (z. B. PHQ-Schweregrad)

## Ausführen

**Entwicklung** im Snowflake Workspace: `dbt_project.yml` öffnen, Profil `dev`, Befehl **Build**.

**Bereitstellen:** Das bereitgestellte Projekt ist eine Momentaufnahme des Workspace.
Nach jeder Änderung neu bereitstellen, sonst nutzen Task und `EXECUTE` den alten Stand.

```sql
CREATE OR REPLACE DBT PROJECT NHANES_DB.ORCHESTRATION.NHANES_DBT
  FROM 'snow://workspace/<BENUTZER>.PUBLIC."<WORKSPACE>"/versions/live/<PFAD_ZUM_PROJEKT>/';
```

**Ausführen** des bereitgestellten Projekts:

```sql
EXECUTE DBT PROJECT NHANES_DB.ORCHESTRATION.NHANES_DBT ARGS = 'build --target dev';
EXECUTE DBT PROJECT NHANES_DB.ORCHESTRATION.NHANES_DBT ARGS = 'build --target prod';
```

## Konventionen

| Bereich | Regel |
|---|---|
| Dateinamen | Englisch, Präfix nach Schicht: `stg_`, `int_`, `dim_`, `fct_` |
| Spalten und Kommentare | Deutsch |
| SQL | Schlüsselwörter und Funktionen in Großbuchstaben |
| Kategorien | Text plus Spalte `…_sortierung` für die Reihenfolge in Power BI |
| Kommentarkopf | jedes Modell beginnt mit Zweck, Grain und fachlichen Regeln |