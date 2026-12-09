-- =============================================================================
-- stg_demographics
-- Demografie, eine Zeile je Person.
--
-- Aufgaben der Staging-Schicht:
--   1. Spaltennamen ohne Anführungszeichen bereitstellen (in RAW kleingeschrieben)
--   2. Datentypen festlegen
--   3. Fehlcodes (Refused / Don't know) laut dictionary_categories zu NULL
-- ROUND fängt Rundungsartefakte aus der XPT-Konvertierung ab.
-- Codes bleiben Zahlen, lesbare Texte entstehen erst im Marts-Layer.
--
-- Alter: NHANES schneidet in den Zyklen 1-4 bei 85 ab, ab Zyklus 5 bei 80.
-- alter_jahre ist deshalb einheitlich bei 80 abgeschnitten.
-- =============================================================================
WITH quelle AS (
    SELECT * FROM {{ source('nhanes_raw', 'demographics') }}
)

SELECT
    -- Schlüssel
    "personen_id"::int                  AS personen_id,
    "personen_id_harmonisiert"::varchar AS personen_id_harmonisiert,
    ROUND("erhebungszyklus")::int       AS erhebungszyklus,

    -- Person
    ROUND("geschlecht")::int                                                        AS geschlecht,
    LEAST(ROUND("alter_jahre"), 80)::int                                            AS alter_jahre,          -- 80 = 80+
    ROUND("alter_jahre")::int                                                       AS alter_jahre_original, -- 85 bzw. 80 = und älter
    ROUND("alter_jahre") >= 80                                                      AS alter_ab_80,
    ROUND("alter_monate")::int                                                      AS alter_monate,
    ROUND("ethnische_gruppe")::int                                                  AS ethnische_gruppe,
    IFF(ROUND("geburtsland") IN (77, 99), NULL, ROUND("geburtsland"))::int          AS geburtsland,
    IFF(ROUND("geburtsland_alt") IN (7, 9), NULL, ROUND("geburtsland_alt"))::int    AS geburtsland_alt,
    IFF(ROUND("familienstand") IN (77, 99), NULL, ROUND("familienstand"))::int      AS familienstand,
    ROUND("schwangerschaftsstatus")::int                                            AS schwangerschaftsstatus,

    -- Bildung
    IFF(ROUND("bildung_erwachsene") IN (7, 9), NULL, ROUND("bildung_erwachsene"))::int              AS bildung_erwachsene,
    IFF(ROUND("bildung_jugendliche") IN (77, 99), NULL, ROUND("bildung_jugendliche"))::int          AS bildung_jugendliche,
    IFF(ROUND("bildung_alt") IN (7, 9), NULL, ROUND("bildung_alt"))::int                            AS bildung_alt,

    -- Einkommen
    IFF(ROUND("haushaltseinkommen") IN (77, 99), NULL, ROUND("haushaltseinkommen"))::int            AS haushaltseinkommen,
    IFF(ROUND("haushaltseinkommen_alt") IN (77, 99), NULL, ROUND("haushaltseinkommen_alt"))::int    AS haushaltseinkommen_alt,
    IFF(ROUND("familieneinkommen") IN (77, 99), NULL, ROUND("familieneinkommen"))::int              AS familieneinkommen,
    IFF(ROUND("familieneinkommen_alt") IN (77, 99), NULL, ROUND("familieneinkommen_alt"))::int      AS familieneinkommen_alt,
    "einkommen_armutsgrenze_ratio"::float                                                           AS einkommen_armutsgrenze_ratio, -- 5 = 5 und mehr

    -- Haushalt
    ROUND("anzahl_haushaltsmitglieder")::int        AS anzahl_haushaltsmitglieder,
    ROUND("anzahl_familienmitglieder")::int         AS anzahl_familienmitglieder,
    ROUND("anzahl_kinder_bis_5")::int               AS anzahl_kinder_bis_5,
    ROUND("anzahl_kinder_6_bis_17")::int            AS anzahl_kinder_6_bis_17,
    ROUND("anzahl_personen_ab_60")::int             AS anzahl_personen_ab_60,

    -- Militär
    IFF(ROUND("militaerdienst") IN (7, 9), NULL, ROUND("militaerdienst"))::int                      AS militaerdienst,
    IFF(ROUND("militaerdienst_alt") IN (7, 9), NULL, ROUND("militaerdienst_alt"))::int              AS militaerdienst_alt,
    IFF(ROUND("militaerdienst_ausland") IN (7, 9), NULL, ROUND("militaerdienst_ausland"))::int      AS militaerdienst_ausland,

    -- Herkunft der Zeile
    _source_file        AS quelldatei,
    _loaded_at          AS geladen_am

FROM quelle