# Entscheidungen

Die wichtigsten Entscheidungen im Projekt und warum sie so getroffen wurden.

## Architektur

| Entscheidung | Begründung |
|---|---|
| **S3 als Landing Zone**, Zugriff über Storage Integration | Rohdaten liegen getrennt vom Warehouse; Snowflake braucht keine AWS-Schlüssel |
| **Wöchentliches vollständiges Neuladen** statt inkrementell | NHANES 2005–2018 ändert sich nicht; Neuladen ist einfacher und in einer Transaktion abgesichert |
| **dbt Projects on Snowflake** | kein zusätzlicher Dienst, Ausführung und Zeitplan direkt in Snowflake |
| **Code komplett in Git** (SQL, dbt, Power BI als `.pbip`) | jede Änderung nachvollziehbar, Umgebung reproduzierbar |

## Kosten

| Entscheidung | Begründung |
|---|---|
| Warehouse X-Small, Generation 1, ohne Query Acceleration | Gen 2 und Query Acceleration kosten mehr Credits und bringen bei kleinen Abfragen keinen Vorteil |
| `AUTO_SUSPEND = 60` | Warehouse pausiert 60 Sekunden nach der letzten Abfrage |
| Resource Monitor mit 2 Credits pro Monat | harte Obergrenze gegen versehentlich hohe Kosten |
| Transiente Datenbank ohne Time Travel | Daten lassen sich jederzeit aus S3 neu laden; keine Speicherkosten für Verlauf |

## Daten

| Entscheidung | Begründung |
|---|---|
| **Nur benötigte Variablen** laden (Spaltenmapping) | NHANES hat tausende Variablen; die Auswahl hält Daten und Kosten klein |
| **Deutsche Spaltennamen**, englische Dateinamen | Spalten für die Fachabteilung lesbar; Dateinamen folgen technischen Konventionen |
| **Fehlcodes werden zu NULL** (Refused, Don't know) | sonst verfälschen Codes wie 77 oder 99 Mittelwerte |
| **Alter einheitlich bei 80 abgeschnitten** | NHANES schneidet bis 2006 bei 85 ab, danach bei 80 |
| **Schlafdauer bei 12 Stunden abgeschnitten** | Frage und Skala ändern sich 2015; so bleiben die Zyklen vergleichbar |

## Fachliche Definitionen

| Entscheidung | Begründung |
|---|---|
| **Grundgesamtheit:** 18+, Zyklen 4–10, untersucht | nur dort wurde der PHQ-9 erhoben |
| **Klinisch relevante Symptomatik ab PHQ-9-Score 10** | üblicher Grenzwert mit guter Trefferquote (Kroenke et al. 2001). Bewusst nicht „Depression“: Der PHQ-9 ist ein Screening, keine ärztliche Diagnose |
| **Score nur bei vollständigem PHQ-9** | Teilsummen wären nicht vergleichbar |
| **Gewicht = Untersuchungsgewicht / 7** | NHANES-Vorgabe für das Zusammenfassen mehrerer Zyklen |
| **Antidepressiva = Multum-Klasse 249** ohne Selegilin und Serotonin | Selegilin wird vor allem gegen Parkinson eingesetzt, Serotonin ist ein Nahrungsergänzungsmittel |

## Datenmodell

| Entscheidung | Begründung | Verworfene Alternative |
|---|---|---|
| **Sternschema** mit einer breiten `dim_person` | einfach für Power BI und für Analysen in Python | Schneeflocke mit mehreren Themen-Dimensionen je Person |
| Symptomschwere und Versorgung in `dim_person` | filtern so beide Faktentabellen ohne bidirektionale Beziehungen | Kategorien in den Faktentabellen |
| Lesbare Kategorien per `CASE` in dbt, mit Sortierspalte | nachvollziehbar, getestet, in Power BI richtig sortiert | Übersetzung über die NHANES-Dictionaries |
| Tests nur für Schlüssel, Beziehungen und feste Kategorien | deckt die häufigsten Fehler ab, bleibt wartbar | umfangreiche Tests auf jede Spalte |

## Zugriff und Sicherheit

| Entscheidung | Begründung |
|---|---|
| Eigene Projektrolle `NHANES_ROLE` statt `ACCOUNTADMIN` | geringste nötige Rechte im täglichen Betrieb |
| Power BI mit eigenem Benutzer, Schlüsselpaar und Leserolle | kein Passwort; nur Lesen auf `ANALYTICS` |
| Keine Konto-IDs, Bucket-Namen oder Schlüssel im Repository | Repository ist öffentlich; Platzhalter statt echter Werte |
| Power BI im Import-Modus | Abfragen nur bei der Aktualisierung, nicht bei jeder Interaktion |