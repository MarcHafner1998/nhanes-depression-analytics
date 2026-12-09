# Ingestion: NHANES-Daten laden und aufbereiten

Erster Schritt der Pipeline. Das Skript lädt die benötigten NHANES-Variablen der Zyklen
1999–2000 bis 2017–2018 direkt von der CDC und speichert je Tabelle eine CSV-Datei.

## Ablauf

1. **Dateien bestimmen:** Über die CDC-Variablenliste wird ermittelt, in welcher Datei
   jede Variable je Zyklus steckt.
2. **Herunterladen und filtern:** Jede XPT-Datei wird heruntergeladen, auf die Spalten aus
   [column_mapping.json](column_mapping.json) reduziert und der Download danach gelöscht.
3. **Zusammenführen:** Die Dateien eines Zyklus werden über die Teilnehmernummer `SEQN`
   verbunden, dann alle Zyklen untereinandergehängt.
4. **Umbenennen und speichern:** Die Spalten erhalten deutsche Namen laut Mapping.
5. **Dictionaries:** Variablenbeschreibungen, Antwortcodes und Arzneimittelkatalog,
   jeweils mit dem deutschen Spaltennamen.

## Aufruf

Im Hauptordner des Repositories:

```bash
pip install -r requirements.txt
python pipeline/ingestion/nhanes_download.py
```

Die Dateien landen in `data/nhanes_reduced/`. Optional lässt sich ein anderer Zielordner angeben:

```bash
python pipeline/ingestion/nhanes_download.py <ausgabe_ordner>
```

## Ergebnis

| Datei | Inhalt |
|---|---|
| `demographics.csv` | Demografie, eine Zeile je Person |
| `questionnaire.csv` | Fragebogen (PHQ-9, Schlaf, Lebensstil, Vorerkrankungen) |
| `occupation.csv` | Beschäftigung |
| `response.csv` | Körpermaße, Blutdruck, Laborwerte |
| `medications.csv` | Medikamente, eine Zeile je Person und Medikament |
| `weights.csv` | Stichprobendesign und Gewichte |
| `dictionary_variablen.csv` | Beschreibung jeder Variable je Zyklus |
| `dictionary_kategorien.csv` | Bedeutung der Antwortcodes je Variable und Zyklus |
| `dictionary_drug_codes.csv` | Arzneimittelkatalog mit Multum-Klassifikation |

Alle Tabellen enthalten `personen_id` (NHANES `SEQN`), `personen_id_harmonisiert`
(`C-` + SEQN) und `erhebungszyklus` (1 = 1999–2000 … 10 = 2017–2018).

Anschließend werden die Dateien in die S3-Landing-Zone hochgeladen
(siehe [pipeline/aws](../aws/)).

## Spalten ergänzen

Neue Variablen werden nur in `column_mapping.json` eingetragen
(`"NHANES-Variable": "deutscher_name"`) und das Skript erneut gestartet.
Die passende CDC-Datei je Zyklus findet das Skript selbst.

## Besonderheiten der NHANES-Daten

| Besonderheit | Behandlung |
|---|---|
| Der Wert 0 ist in XPT-Dateien als 5.4e-79 gespeichert | wird auf 0 gesetzt |
| Ganze Zahlen kommen als Kommazahlen | werden als ganze Zahlen geschrieben |
| Eine Variable steckt teils in mehreren Dateien | die Datei mit den meisten gesuchten Variablen wird genutzt |
| Pandemie-Zyklus 2017–2020 (`P_`-Dateien) | nicht enthalten |

## Quelle

National Health and Nutrition Examination Survey (NHANES), CDC / NCHS:
<https://wwwn.cdc.gov/nchs/nhanes/>. Die Daten sind gemeinfrei.