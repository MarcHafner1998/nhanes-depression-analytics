# NHANES Depression Analytics

Wie verbreitet sind depressive Symptome in der US-Bevölkerung, und welche Faktoren hängen damit zusammen?
Dieses Projekt untersucht das **PHQ-9-Depressionsscreening** der US-Gesundheitsstudie
[NHANES](https://www.cdc.gov/nchs/nhanes/) für die Jahre **2005–2018** – von der Datenpipeline
über statistische Hypothesentests bis zu Machine-Learning-Modellen.


## Kernergebnisse

**Statistik** ([Details](statistics/)): Alle acht vorab festgelegten Hypothesen zeigen signifikante Unterschiede im PHQ-9-Score, die Effekte sind aber durchweg klein.

- Am stärksten unterscheiden sich die Gruppen nach **Einkommen** (bis 2,3 Punkte), **Rauchen** (1,8 Punkte) und **Beschäftigung** (1,4 Punkte).
- Ohne Erwerbstätigkeit ist eine Depression **mehr als doppelt so häufig** (10,7–12,5 % statt 5,0 %).
- Das **Alter** spielt praktisch keine Rolle: Die Unterschiede sind signifikant, erklären aber nur 0,2 % der Unterschiede zwischen Personen.

> _Ergebnisse aus Power BI und Machine Learning folgen._


## Fragestellungen

1. Wie häufig ist eine klinisch relevante depressive Symptomatik (PHQ-9 ≥ 10), und wie hat sich das 2005–2018 entwickelt?
2. Welche Unterschiede zeigen sich nach Alter, Geschlecht, Einkommen, Bildung und Lebensstil?
3. Wie gut werden Personen mit klinisch relevanter Symptomatik versorgt (Antidepressiva, Kontakt zu Fachkräften)?
4. Lässt sich ein auffälliges Screening aus soziodemografischen und gesundheitlichen Merkmalen vorhersagen?
5. Gibt es typische Gruppen (Cluster) mit ähnlichem Gesundheits- und Lebensstilprofil?

Der PHQ-9 ist ein Screening-Fragebogen und ersetzt keine ärztliche Diagnose.


## Architektur

> _Abbildung folgt._

Die Pipeline läuft wöchentlich automatisch: Snowflake lädt die Daten aus S3, dbt baut das Sternschema neu auf und prüft es mit Tests. Power BI nutzt das Sternschema in Snowflake. Statistik und Machine Learning arbeiten direkt mit den reduzierten CSV-Dateien aus der Ingestion (`data/nhanes_reduced/`) und sind so ohne Snowflake-Zugang reproduzierbar.


## Projektstruktur

```
nhanes-depression-analytics/
├── data/nhanes_reduced/       # reduzierte NHANES-CSV-Dateien (nicht im Git-Repo)
├── pipeline/
│   ├── ingestion/             # Download und Aufbereitung der NHANES-Daten
│   ├── aws/                   # S3-Landing-Zone und IAM-Policies
│   └── snowflake/             # Account-Setup, Raw-Layer und dbt-Projekt
├── statistics/                # Hypothesentests zu Gruppenunterschieden im PHQ-9
├── requirements.txt
└── README.md
```

| Teilprojekt | Inhalt |
|---|---|
| [pipeline/ingestion](pipeline/ingestion/) | NHANES-Variablen von der CDC laden, zusammenführen und als CSV speichern |
| [pipeline/aws](pipeline/aws/) | S3-Bucket als Landing-Zone, Zugriff für Snowflake über IAM-Rolle |
| [pipeline/snowflake](pipeline/snowflake/) | Wöchentlicher Load aus S3, dbt-Modelle bis zum Sternschema |
| [statistics](statistics/) | Gewichtete Hypothesentests H1–H8 mit Effektgrößen |



## Technologien

| Bereich | Werkzeuge |
|---|---|
| Speicher | AWS S3 |
| Data Warehouse | Snowflake (Tasks, Stages, Rollenkonzept, Resource Monitor) |
| Transformation | dbt (Snowflake-nativ), Sternschema, Datenqualitätstests |
| Visualisierung | Power BI, Streamlit |
| Machine Learning | Python (pandas, scikit-learn) |
| Statistik | Python (pandas, SciPy, statsmodels) |
| Versionierung | Git, GitHub |


## Datengrundlage

- **Quelle:** National Health and Nutrition Examination Survey (NHANES), CDC / NCHS
- **Zeitraum:** Erhebungszyklen 2005–2006 bis 2017–2018
- **Umfang:** rund 70.000 Teilnehmende, davon etwa 36.000 Erwachsene mit PHQ-9
- **Gewichtung:** Alle Kennzahlen sind mit den NHANES-Stichprobengewichten auf die US-Bevölkerung hochgerechnet.


## Reproduzieren

**Statistik** (und später Machine Learning) laufen lokal und brauchen nur Python:

```bash
python -m venv .venv
source .venv/bin/activate        # Windows: .venv\Scripts\activate
pip install -r requirements.txt

python pipeline/ingestion/nhanes_download.py   # erzeugt data/nhanes_reduced/
jupyter lab                                     # Notebooks in statistics/notebooks/ von 01 bis 03 ausführen
```

**Pipeline** (AWS, Snowflake, dbt): Die Einrichtung ist in den READMEs der jeweiligen Ordner beschrieben, beginnend mit [pipeline/aws](pipeline/aws/).


## Lizenz und Quellen

- Code: [MIT License](LICENSE)
- Daten: NHANES, gemeinfrei (U.S. Centers for Disease Control and Prevention)
- PHQ-9: Kroenke, K., Spitzer, R. L., & Williams, J. B. (2001). The PHQ-9: Validity of a brief depression severity measure. *Journal of General Internal Medicine*, 16(9), 606–613.