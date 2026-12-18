# Depressive Symptomatik in den USA: Gruppenunterschiede bezüglich PHQ-9-Score (NHANES 2005–2018)

Dieses Teilprojekt untersucht mit statistischen Hypothesentests, ob sich die depressive Symptomatik zwischen Bevölkerungsgruppen in den USA unterscheidet. Grundlage ist der **National Health and Nutrition Examination Survey (NHANES)**, eine repräsentative Gesundheitsstudie der US-Gesundheitsstatistikbehörde NCHS.

> **Kurz gesagt:** Alle acht vorab festgelegten Hypothesen bestätigen signifikante Unterschiede im PHQ-9-Score, die Effekte sind aber durchweg klein. Am stärksten unterscheiden sich die Gruppen nach **Einkommen** (bis 2,3 Punkte), **Rauchen** (1,8 Punkte) und **Beschäftigung** (1,4 Punkte). Ohne Erwerbstätigkeit ist eine Depression mehr als doppelt so häufig. Das Alter spielt praktisch keine Rolle.

**Schwerpunkte:**
- **Hypothesentests auf Gruppenunterschiede:** Vergleiche von zwei und mehreren Gruppen sowie Tests für kategoriale Daten
- **Survey-Design:** Gewichte machen die Ergebnisse auf die US-Bevölkerung übertragbar (nicht nur auf die Stichprobe), Cluster-Standardfehler berücksichtigen, dass sich Menschen aus derselben Region ähneln

---

## Fragestellung

Unterscheidet sich die Schwere depressiver Symptome (PHQ-9-Score) zwischen Gruppen nach Geschlecht, Gesundheitszustand, Lebensstil und sozialer Lage?

### Zielvariable: PHQ-9

Der **Patient Health Questionnaire (PHQ-9)** ist ein etablierter Screening-Fragebogen für Depression. Neun Fragen erfassen, wie oft in den letzten zwei Wochen typische Symptome aufgetreten sind (0 = überhaupt nicht bis 3 = beinahe jeden Tag).

- **Score** (0–27): Hauptvariable für alle Hypothesen
- **Depression ja/nein** (Score ≥ 10): etablierter Grenzwert für eine mindestens mittelgradige Symptomatik

---

## Vorab festgelegte Hypothesen

Alle Hypothesen wurden vor der Analyse festgelegt. Die Erwartung dient nur der Einordnung.

| # | Gruppierung | Kategorien | Testtyp | Erwartung |
|---|---|---|---|---|
| H1 | Geschlecht | männlich / weiblich | 2 Gruppen | Frauen höher |
| H2 | Bluthochdruck | ja / nein | 2 Gruppen | leicht höher |
| H3 | Adipositas | BMI ≥ 30 / < 30 | 2 Gruppen | leicht höher |
| H4 | Raucherstatus | nie / ehemalig / aktuell | mehrere Gruppen | aktuell Rauchende am höchsten |
| H5 | Einkommen | < 1 / 1–2 / 2–4 / ≥ 4 (Vielfaches der Armutsgrenze) | mehrere Gruppen | unterhalb der Armutsgrenze am höchsten, sinkt mit steigendem Einkommen |
| H6 | Alter | 18–39 / 40–59 / 60+ | mehrere Gruppen | nichtlinear |
| H7 | Beschäftigung | erwerbstätig / arbeitssuchend / nicht erwerbstätig | mehrere Gruppen | arbeitssuchend höher |
| H8 | Depression (PHQ ≥ 10) × Beschäftigung | Prävalenzen | kategorial | arbeitssuchend höher |

H7 und H8 testen bewusst dieselbe Gruppierung, einmal über den Score und einmal über den klinischen Grenzwert. So wird sichtbar, ob sich die Aussage je nach Operationalisierung ändert.

### Entscheidungsregeln

- **Population:** Erwachsene ab 18 Jahren, Erhebungszyklen 2005–2006 bis 2017–2018 (nur in diesen Zyklen wurde der PHQ-9 erhoben)
- **Fehlende Werte:** Die Antworten „verweigert“ und „weiß nicht“ gelten als fehlend. Der PHQ-Score wird nur gebildet, wenn alle neun Fragen beantwortet sind. Fehlende Werte in einer Gruppierungsvariable schließen eine Person nur aus dem jeweiligen Test aus.
- **Signifikanzniveau:** α = 0,05
- **Hauptanalyse:** gewichtete Regression mit Cluster-Standardfehlern (Regionen/PSUs). Paarweise Vergleiche werden innerhalb jeder Hypothese nach Holm korrigiert.
- **Klassische Tests zum Vergleich:** Welch-t-Test bzw. Welch-ANOVA, weil die Gruppen sehr unterschiedlich groß sind und die Streuungen ungleich (siehe EDA). Dazu Mann-Whitney-U bzw. Kruskal-Wallis als Robustheitscheck wegen der schiefen Verteilung.
- **Multiples Testen:** Holm-Korrektur über alle acht Hypothesen

---

## Methodik

**Gruppenvergleich als gewichtete Regression:** Eine Regression mit nur einer Gruppenvariable liefert genau die Gruppenmittelwerte. Der Achsenabschnitt ist der Mittelwert der Referenzgruppe, jeder Koeffizient die Differenz einer Gruppe dazu. Mit Gewichten ergeben sich die Werte für die US-Bevölkerung. Cluster-Standardfehler berücksichtigen, dass sich Menschen aus derselben Region ähneln.

![Regression als Gruppenvergleich](figures/03_regression_als_gruppenvergleich.png)

**Effektgrößen:** Bei rund 36.000 Personen wird fast jeder Unterschied signifikant. Entscheidend ist deshalb die Effektgröße: Cohen's d (2 Gruppen), η² (mehrere Gruppen) bzw. Cramér's V (H8).

---

## Daten

**Quelle:** [NHANES](https://www.cdc.gov/nchs/nhanes/), National Center for Health Statistics (CDC). Die Notebooks nutzen die reduzierten CSV-Dateien aus `data/nhanes_reduced/`, die das Ingestion-Skript dieses Repositories erzeugt (siehe [pipeline/ingestion](../pipeline/ingestion/)).

**Analysestichprobe:** 36.259 Erwachsene ab 18 Jahren mit vollständigem PHQ-9 aus 7 Erhebungszyklen (2005–2018)

---

## Projektstruktur

```
nhanes-depression-analytics/
├── data/nhanes_reduced/                # von pipeline/ingestion erzeugt (nicht im Git-Repo)
├── requirements.txt
└── statistics/
    ├── README.md
    ├── data/processed/                 # wird von Notebook 01 erzeugt (nicht im Git-Repo)
    ├── notebooks/
    │   ├── 01_datenaufbereitung.ipynb
    │   ├── 02_eda.ipynb
    │   └── 03_hypothesentests.ipynb
    └── figures/                        # Grafiken der Notebooks
```

| Notebook | Inhalt |
|---|---|
| 01_datenaufbereitung | Zusammenführen, Bereinigen, PHQ-Score, Gruppierungsvariablen, Gewichte |
| 02_eda | Datenqualität, Gruppengrößen, Verteilung des PHQ-Scores, Stichprobe vs. Bevölkerung |
| 03_hypothesentests | H1–H8: gewichtete Tests, paarweise Vergleiche, Effektgrößen, klassische Tests, Zusammenfassung |

---

## Befunde der explorativen Analyse

Die EDA prüft, ob die vorab festgelegten Tests wie geplant durchführbar sind.

**Der PHQ-9-Score ist stark rechtsschief.** Ein Drittel der Befragten hat den Score 0, der Median liegt bei 2. Deshalb werden parametrische und nichtparametrische Tests nebeneinander gerechnet.

![Verteilung des PHQ-9-Scores](figures/02_phq9_verteilung.png)

**Die Gewichtung verändert das Bild deutlich.** In der Stichprobe liegen 22 % unter der Armutsgrenze, in der US-Bevölkerung 14 %. Ältere und Nicht-Erwerbstätige sind ebenfalls überrepräsentiert. Ungewichtet würde man den Anteil mit Depression überschätzen: 8,7 % statt 7,7 %.

![Anteile in Stichprobe und US-Bevölkerung](figures/02_gewichtung_anteile.png)

**Weitere Prüfpunkte:**
- Alle Gruppen sind groß genug. Die kleinste Gruppe (arbeitssuchend) umfasst 1.339 Personen. Die Gruppen sind aber sehr ungleich groß.
- Fehlende Werte sind gering, außer beim Einkommen (8,5 %).

---

## Ergebnisse

| # | Gruppierung | Wichtigster Unterschied (gewichtet) | Effektgröße | H₀ verworfen |
|---|---|---|---|---|
| H1 | Geschlecht | Frauen +0,94 Punkte | d = 0,23 (klein) | ja |
| H2 | Bluthochdruck | mit Bluthochdruck +0,82 Punkte | d = 0,20 (klein) | ja |
| H3 | Adipositas | mit Adipositas +0,76 Punkte | d = 0,18 (sehr klein) | ja |
| H4 | Raucherstatus | aktuell vs. nie: +1,79 Punkte | η² = 0,029 (klein) | ja |
| H5 | Einkommen | ≥ 4 vs. < 1: −2,34 Punkte | η² = 0,041 (klein) | ja |
| H6 | Alter | 60+ vs. 40–59: −0,46 Punkte | η² = 0,002 (vernachlässigbar) | ja |
| H7 | Beschäftigung | nicht erwerbstätig vs. erwerbstätig: +1,37 Punkte | η² = 0,026 (klein) | ja |
| H8 | Depression × Beschäftigung | 5,0 % vs. 10,7 % vs. 12,5 % | V = 0,13 (klein) | ja |

Alle p-Werte < 0,001, auch nach Holm-Korrektur. Die klassischen ungewichteten Tests kommen in allen Fällen zur selben Entscheidung.

![Unterschiede zur Referenzgruppe](figures/03_unterschiede_uebersicht.png)

![Anteil mit Depression nach Beschäftigung](figures/03_h8_depression_beschaeftigung.png)

**Erkenntnisse:**
- **Soziale Lage wiegt am schwersten:** Einkommen, Beschäftigung und Rauchen zeigen die größten Unterschiede.
- **Signifikant heißt nicht relevant:** Beim Alter ist jeder Unterschied signifikant, erklärt aber nur 0,2 % der Unterschiede zwischen Personen.
- **Arbeitssuchende sind nicht stärker belastet als andere Nicht-Erwerbstätige** (H7: p = 0,30; H8: p = 0,07), entgegen der Erwartung.
- **Score und Grenzwert führen zur selben Aussage** (H7 vs. H8). Beim Anteil mit Depression sind die Unterschiede aber relativ größer, sie zeigen sich also besonders bei stark Belasteten.

---

## Limitationen

- **Zusammenhänge, keine Ursachen:** Querschnittsdaten zeigen nicht, ob z. B. Arbeitslosigkeit depressiv macht oder Depression zu Arbeitslosigkeit führt.
- **Keine Kontrolle weiterer Merkmale:** Jede Gruppierung wird für sich getestet. Viele Merkmale hängen zusammen (z. B. Einkommen und Beschäftigung, Alter und Bluthochdruck).
- **Screening statt Diagnose:** Der PHQ-9 erfasst selbst berichtete Symptome, keine klinische Diagnose.
- **Selbstauskunft:** Bluthochdruck, Rauchen und Beschäftigung beruhen auf Angaben der Befragten.
- **Vereinfachtes Stichprobendesign:** Die Standardfehler berücksichtigen Gewichte und Regionen (PSUs), aber nicht die Strata. Die Tests sind dadurch eher vorsichtig.
- **Klassische Tests ungewichtet:** Welch- und Rangtests gelten nur für die Stichprobe und dienen ausschließlich dem Vergleich.
- **Einkommen:** Bei 8,5 % der Befragten fehlt die Angabe. Wer sein Einkommen nicht angibt, unterscheidet sich möglicherweise von den übrigen Befragten.

---

## Reproduzieren

Alle Befehle im Hauptordner des Repositories:

```bash
python -m venv .venv
source .venv/bin/activate        # Windows: .venv\Scripts\activate
pip install -r requirements.txt

# NHANES-Daten herunterladen
python pipeline/ingestion/nhanes_download.py

jupyter lab
```

Die Notebooks in `statistics/notebooks/` werden in der Reihenfolge 01 → 03 ausgeführt. Notebook 01 erzeugt `statistics/data/processed/analysis_df.parquet`, auf dem die weiteren Notebooks aufbauen.
