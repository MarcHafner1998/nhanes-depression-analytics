# Datenmodell

Das Sternschema in Snowflake (`NHANES_DB.ANALYTICS`) ist die gemeinsame Grundlage für
Power BI, Statistik und Machine Learning. Es wird von dbt aufgebaut
(siehe [pipeline/snowflake/dbt](../pipeline/snowflake/dbt/)).

## Überblick

```mermaid
erDiagram
    dim_cycle  ||--o{ fct_phq9_screening : erhebungszyklus
    dim_person ||--|| fct_phq9_screening : personen_id
    dim_person ||--o{ fct_medication     : personen_id
    dim_drug   ||--o{ fct_medication     : arzneimittel_id
    dim_cycle  ||--o{ fct_medication     : erhebungszyklus
```

| Tabelle | Typ | Grain | Zeilen |
|---|---|---|---|
| `fct_phq9_screening` | Fakt | eine Zeile je Person | 40.496 |
| `fct_medication` | Fakt | eine Zeile je Person und Medikament | 83.180 |
| `dim_person` | Dimension | eine Zeile je Person | 40.496 |
| `dim_drug` | Dimension | eine Zeile je Arzneimittel | 1.551 |
| `dim_cycle` | Dimension | eine Zeile je Erhebungszyklus | 7 |

## Grundgesamtheit

Alle Tabellen enthalten dieselben Personen:

| Kriterium | Grund |
|---|---|
| Erhebungszyklen 4–10 (2005–2018) | nur in diesen Zyklen wurde der PHQ-9 erhoben |
| Alter ab 18 Jahren | der PHQ-9 wird nur Erwachsenen gestellt |
| untersucht (Untersuchungsgewicht > 0) | der PHQ-9 ist Teil der Untersuchung |

Personen ohne vollständig beantworteten PHQ-9 bleiben enthalten (Schweregrad „Unvollständig“
bzw. „Nicht erhoben“), damit die Antwortquote sichtbar bleibt.

## Faktentabellen

### `fct_phq9_screening`

| Gruppe | Spalten |
|---|---|
| Schlüssel | `personen_id`, `erhebungszyklus` |
| Stichprobe | `gewicht_phq`, `psu`, `stichprobenschicht` |
| PHQ-9 | `phq_score`, `phq_vollstaendig`, `klinisch_relevant_ja`, `suizidgedanken_ja`, `phq_beeintraechtigung_alltag`, 9 Einzelfragen |
| Schlaf und Aktivität | `schlafdauer_stunden`, `aktivitaet_minuten_woche`, `sitzen_minuten_pro_tag` |
| Körper | `bmi`, `bauchumfang_cm`, `blutdruck_sys`, `blutdruck_dia` |
| Labor | `hba1c`, `cholesterin_gesamt`, `cholesterin_hdl`, `crp`, `crp_hochsensitiv`, `vitamin_d`, `tsh` |
| Rauchen und Alkohol | `zigaretten_pro_tag`, `drinks_pro_trinktag` |

### `fct_medication`

`personen_id`, `erhebungszyklus`, `arzneimittel_id`, `einnahmedauer_tage`,
`ist_antidepressivum`, `grund_depression`, `grund_icd10_1`

Nur Zeilen mit eingenommenem Medikament. Der Einnahmegrund wird erst ab Zyklus 8 (2013–2014) erhoben.

## Dimensionen

### `dim_person`

Alle Merkmale als lesbare Kategorien, jeweils mit einer Spalte `…_sortierung` für die
fachliche Reihenfolge in Power BI.

| Gruppe | Merkmale |
|---|---|
| Demografie | Geschlecht, Alter, Altersgruppe, ethnische Gruppe, Familienstand |
| Sozialer Status | Bildung, Einkommensgruppe, Beschäftigungsstatus, erwerbstätig, krankenversichert |
| Lebensstil | Raucherstatus, Aktivitätsniveau, WHO-Empfehlung erfüllt, Schlafdauer-Gruppe |
| Körperliche Gesundheit | Gesundheitszustand, BMI-Kategorie, Blutdruck erhöht, Diabetes, Bluthochdruck, chronische Erkrankungen (Anzahl und Gruppe) |
| Psychische Gesundheit | Symptomschwere (PHQ-9), klinisch relevante Symptomatik |
| Versorgung | nimmt Antidepressiva, Kontakt zu psychischer Fachkraft, Versorgung (keine / nur Antidepressiva / nur Fachkraft / beides) |

### `dim_drug`

Arzneimittelkatalog (Multum) mit Haupt- und Unterklasse, `ist_antidepressivum`
und `antidepressiva_gruppe`.

### `dim_cycle`

Zeitraum je Zyklus (z. B. „2005-2006“) und welche Themen erhoben wurden.

## Designentscheidungen

| Entscheidung | Grund |
|---|---|
| Zahlen in den Fakten, Kategorien in den Dimensionen | klare Trennung: gerechnet wird mit Fakten, gefiltert mit Dimensionen |
| Symptomschwere und Versorgung in `dim_person` | filtern so auch `fct_medication`, ohne bidirektionale Beziehungen |
| Eine breite `dim_person` statt mehrerer Themen-Dimensionen | echtes Sternschema statt Schneeflocke; einfacher in Power BI |
| Lesbare Texte per `CASE` in dbt | nachvollziehbar und getestet; die NHANES-Dictionaries bleiben Nachschlagewerk |

## Verwendung in Power BI

Alle Beziehungen sind n:1 mit einfachem Kreuzfilter (Dimension → Fakt).
Die Beziehung `dim_person` → `fct_phq9_screening` ist inhaltlich 1:1, wird aber als n:1
angelegt, damit es nur einen Filterweg zu `fct_medication` gibt.