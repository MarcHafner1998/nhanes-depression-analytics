"""NHANES 1999–2018 von der CDC laden und als CSV-Dateien speichern.

Je XPT-Datei: herunterladen, auf die Spalten aus column_mapping.json filtern,
Download löschen. Danach je Tabelle umbenennen und als CSV speichern,
dazu drei Dictionaries (Variablen, Antwortcodes, Arzneimittel).

"""
import json
import re
import sys
import tempfile
import urllib.request
from concurrent.futures import ThreadPoolExecutor
from functools import reduce
from pathlib import Path

import pandas as pd

BASIS = Path(__file__).resolve().parent
ZIEL = Path(sys.argv[1]) if len(sys.argv) > 1 else BASIS.parents[1] / "data" / "nhanes_reduced"

CDC = "https://wwwn.cdc.gov/Nchs/Data/Nhanes/Public/{}/DataFiles/{}"
LISTE = "https://wwwn.cdc.gov/nchs/nhanes/search/variablelist.aspx?Component={}"
ZYKLUS = {str(j): i + 1 for i, j in enumerate(range(1999, 2018, 2))}    # "1999" -> 1 … "2017" -> 10
SCHLUESSEL = ["SEQN", "SEQN_new", "SDDSRVYR"]                           # erzeugt das Skript selbst

MAPPING = json.loads((BASIS / "column_mapping.json").read_text(encoding="utf-8"))
TABELLEN = {t: s for t, s in MAPPING.items() if not t.startswith("dictionary")}
NEU = {alt: neu for spalten in MAPPING.values() for alt, neu in spalten.items()}   # NHANES -> deutsch


def seite(url):
    return urllib.request.urlopen(url).read().decode("utf-8", "replace")


def zeilen(html):
    """Alle Tabellenzeilen einer HTML-Seite als Listen von Zellentexten."""
    for tr in re.findall(r"<tr>(.*?)</tr>", html, re.S):
        yield [" ".join(re.sub(r"<[^>]+>", " ", td).split()) for td in re.findall(r"<td[^>]*>(.*?)</td>", tr, re.S)]


def xpt(jahr, datei):
    """XPT-Datei herunterladen, einlesen und den Download wieder löschen."""
    with tempfile.TemporaryDirectory() as tmp:
        pfad = Path(tmp) / f"{datei}.xpt"
        urllib.request.urlretrieve(CDC.format(jahr, pfad.name), pfad)
        df = pd.read_sas(pfad, format="xport", encoding="latin-1")

    # SAS speichert 0 als 5.4e-79; ganze Zahlen sollen nicht als 1.0 in der CSV landen
    for c in df.select_dtypes("number"):
        df[c] = df[c].mask(df[c].abs() < 1e-10, 0)
        if (df[c].dropna() % 1 == 0).all():
            df[c] = df[c].astype("Int64")
    return df


def lade(jahr, datei, spalten):
    """Eine Datei laden und nur SEQN und die benötigten Spalten behalten."""
    try:
        df = xpt(jahr, datei)
    except Exception as e:
        print(f"  ! {datei}: {e}")
        return None
    return df[["SEQN"] + [c for c in spalten if c in df.columns]]


def codebook(jahr, datei, spalten):
    """Antwortcodes (Code -> Bedeutung) der benötigten Spalten aus der CDC-Dokumentation."""
    try:
        html = seite(CDC.format(jahr, f"{datei}.htm"))
    except Exception:
        return []
    ergebnis = []
    for block in html.split('<h3 class="vartitle" id="')[1:]:     # ein Abschnitt je Variable
        var = block.split('"', 1)[0]
        if var in spalten:
            ergebnis += [(NEU[var], var, ZYKLUS[jahr], datei, td[0], td[1]) for td in zeilen(block) if len(td) >= 2]
    return ergebnis


def main():
    # 1. CDC-Variablenliste: In welcher Datei steckt welche Variable je Zyklus?
    #    (nur öffentliche Dateien 1999–2018, ohne Pandemie-Dateien "P_")
    print("Lade CDC-Variablenliste …", flush=True)
    vl = pd.DataFrame(
        [(td[0], td[2], td[4], td[3], td[1])
         for comp in ["Demographics", "Examination", "Laboratory", "Questionnaire"]
         for td in zeilen(seite(LISTE.format(comp)))
         if len(td) == 8 and td[7] == "None" and td[4] in ZYKLUS and not td[2].startswith("P_")],
        columns=["variable", "datei", "jahr", "dateibeschreibung", "beschreibung"],
    ).drop_duplicates(["variable", "datei", "jahr"])

    # 2. Je Tabelle die benötigten Dateien bestimmen. Steckt eine Variable in mehreren Dateien,
    #    gewinnt die Datei mit den meisten gesuchten Variablen (z. B. DEMO statt Spezialdatei).
    plan = []
    for tabelle, spalten in TABELLEN.items():
        t = vl[vl["variable"].isin(spalten) & ~vl["variable"].isin(SCHLUESSEL)].copy()
        t["anzahl"] = t.groupby(["jahr", "datei"])["variable"].transform("size")
        t = t.sort_values("anzahl", ascending=False, kind="stable").drop_duplicates(["variable", "jahr"])
        plan.append(t.assign(tabelle=tabelle))
    plan = pd.concat(plan)

    # 3. Dateien parallel laden (jede nur einmal), dazu Codebooks und Arzneimittelkatalog
    auftraege = plan.groupby(["jahr", "datei"])["variable"].apply(set).to_dict()
    print(f"Lade {len(auftraege)} XPT-Dateien …", flush=True)
    with ThreadPoolExecutor(max_workers=8) as pool:
        daten = {k: pool.submit(lade, *k, v) for k, v in auftraege.items()}
        codes = [pool.submit(codebook, *k, v) for k, v in auftraege.items()]
        drug = pool.submit(xpt, "1988", "RXQ_DRUG")
    daten = {k: f.result() for k, f in daten.items()}

    # 4. Je Tabelle: Dateien eines Zyklus über SEQN verbinden, Zyklen untereinander,
    #    Spalten ordnen und umbenennen, speichern
    ZIEL.mkdir(parents=True, exist_ok=True)
    for tabelle, gruppe in plan.groupby("tabelle", sort=False):
        spalten = TABELLEN[tabelle]
        teile = []
        for jahr, g in gruppe.groupby("jahr"):
            dfs = [daten[(jahr, d)][["SEQN"] + [c for c in v if c in daten[(jahr, d)].columns]]
                   for d, v in g.groupby("datei")["variable"] if daten[(jahr, d)] is not None]
            if dfs:
                df = reduce(lambda a, b: a.merge(b, on="SEQN", how="outer"), dfs)
                df.insert(0, "SDDSRVYR", ZYKLUS[jahr])
                df.insert(1, "SEQN_new", "C-" + df["SEQN"].astype(int).astype(str))
                teile.append(df)

        df = pd.concat(teile, ignore_index=True)
        df = df[[c for c in spalten if c in df.columns]].rename(columns=spalten)
        name = tabelle.replace("_clean", "").removesuffix(".csv") + ".csv"
        df.to_csv(ZIEL / name, index=False)
        print(f"✓ {name}: {len(df)} Zeilen, {df.shape[1]} Spalten")

    # 5. Dictionaries, jeweils mit deutschem Spaltennamen
    variablen = plan.drop_duplicates(["variable", "jahr", "datei"]).assign(
        spalte_neu=lambda d: d["variable"].map(NEU), erhebungszyklus=lambda d: d["jahr"].map(ZYKLUS))
    variablen = variablen.sort_values(["spalte_neu", "erhebungszyklus"])[
        ["spalte_neu", "variable", "erhebungszyklus", "datei", "dateibeschreibung", "beschreibung"]]
    variablen.to_csv(ZIEL / "dictionary_variables.csv", index=False)

    kategorien = pd.DataFrame([z for f in codes for z in f.result()],
                              columns=["spalte_neu", "variable", "erhebungszyklus", "datei", "code", "bedeutung"])
    kategorien.sort_values(["spalte_neu", "erhebungszyklus"], kind="stable").to_csv(
        ZIEL / "dictionary_categories.csv", index=False)

    arzneimittel = drug.result().rename(columns=NEU)
    arzneimittel.to_csv(ZIEL / "dictionary_drug_codes.csv", index=False)

    print(f"✓ Dictionaries: {len(variablen)} Variablen, {len(kategorien)} Codes, {len(arzneimittel)} Arzneimittel")


if __name__ == "__main__":
    main()