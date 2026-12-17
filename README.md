# NHANES Depression Analytics

Wie verbreitet sind depressive Symptome in der US-Bevölkerung, und welche Faktoren hängen damit zusammen?
Dieses Projekt untersucht das **PHQ-9-Depressionsscreening** der US-Gesundheitsstudie
[NHANES](https://www.cdc.gov/nchs/nhanes/) für die Jahre **2005–2018** – von der Datenpipeline
über statistische Hypothesentests bis zu Machine-Learning-Modellen.


## Kernergebnisse

> _Folgt nach Abschluss der Analysen._


## Fragestellungen

1. Wie häufig sind depressive Symptome (PHQ-9 ≥ 10), und wie hat sich das 2005–2018 entwickelt?
2. Welche Unterschiede zeigen sich nach Alter, Geschlecht, Einkommen, Bildung und Lebensstil?
3. Lässt sich ein auffälliges Screening aus soziodemografischen und gesundheitlichen Merkmalen vorhersagen?
4. Gibt es typische Gruppen (Cluster) mit ähnlichem Gesundheits- und Lebensstilprofil?


## Architektur

> _Abbildung folgt._

Die Pipeline läuft wöchentlich automatisch: Snowflake lädt die Daten aus S3, dbt baut das Sternschema neu auf und prüft es mit Tests. Power BI nutzt das Sternschema in Snowflake. Statistik und Machine Learning arbeiten direkt mit den reduzierten CSV-Dateien aus der Ingestion (`data/nhanes_reduced/`) und sind so ohne Snowflake-Zugang reproduzierbar.


## Projektstruktur

> _Projektstruktur folgt._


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
> _Anleitung folgt._


## Lizenz und Quellen

- Code: [MIT License](LICENSE)
- Daten: NHANES, gemeinfrei (U.S. Centers for Disease Control and Prevention)
- PHQ-9: Kroenke, K., Spitzer, R. L., & Williams, J. B. (2001). The PHQ-9: Validity of a brief depression severity measure. *Journal of General Internal Medicine*, 16(9), 606–613.