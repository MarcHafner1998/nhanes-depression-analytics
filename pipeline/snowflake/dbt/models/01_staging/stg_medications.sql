-- =============================================================================
-- stg_medications
-- Verschreibungspflichtige Medikamente der letzten 30 Tage.
-- Eine Zeile je Person und Medikament; Personen ohne Medikamente haben eine
-- Zeile ohne arzneimittel_id.
--
-- Fehlcodes laut dictionary_categories:
--   Zahlenspalten: 7 / 9 bzw. 77777 / 99999
--   Textspalten:   '55555' (Unknown), '77777' (Refused), '99999' (Don't know)
-- Einnahmegrund (ICD-10) wird erst ab Zyklus 8 (2013-2014) erhoben.
-- =============================================================================
WITH quelle AS (
    SELECT * FROM {{ source('nhanes_raw', 'medications') }}
)

SELECT
    -- Schlüssel
    "personen_id"::int                      AS personen_id,
    "personen_id_harmonisiert"::varchar     AS personen_id_harmonisiert,
    ROUND("erhebungszyklus")::int           AS erhebungszyklus,

    -- Angaben zur Person
    CASE ROUND("medikamente_30_tage")
        WHEN 1 THEN TRUE
        WHEN 2 THEN FALSE
    END                                     AS medikamente_30_tage, -- 7 / 9 -> NULL
    ROUND("anzahl_medikamente")::int        AS anzahl_medikamente,

    -- Medikament
    IFF(TRIM("arzneimittel_id") IN ('', '55555', '77777', '99999'), NULL, TRIM("arzneimittel_id"))          AS arzneimittel_id,
    IFF(TRIM("arzneimittel_name") IN ('', '55555', '77777', '99999'), NULL, TRIM("arzneimittel_name"))      AS arzneimittel_name,
    IFF(ROUND("einnahmedauer_tage") IN (77777, 99999), NULL, ROUND("einnahmedauer_tage"))::int              AS einnahmedauer_tage,
    ROUND("packung_gesehen")::int                                                                           AS packung_gesehen, -- 1 Ja, 2 Nein, 3 nur Apothekenausdruck

    -- Einnahmegrund (ab Zyklus 8)
    IFF(TRIM("grund_icd10_1") IN ('', '55555', '77777', '99999'), NULL, TRIM("grund_icd10_1"))      AS grund_icd10_1,
    NULLIF(TRIM("grund_icd10_2"), '')                                                               AS grund_icd10_2,
    NULLIF(TRIM("grund_icd10_3"), '')                                                               AS grund_icd10_3,
    NULLIF(TRIM("grund_text_1"), '')                                                                AS grund_text_1,
    NULLIF(TRIM("grund_text_2"), '')                                                                AS grund_text_2,
    NULLIF(TRIM("grund_text_3"), '')                                                                AS grund_text_3,

    -- Herkunft der Zeile
    _source_file        AS quelldatei,
    _loaded_at          AS geladen_am

FROM quelle