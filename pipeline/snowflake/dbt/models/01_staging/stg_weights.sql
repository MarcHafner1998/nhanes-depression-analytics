-- =============================================================================
-- stg_weights
-- Stichprobendesign und Gewichte, eine Zeile je Person.
--
-- Gewichte rechnen die Stichprobe auf die US-Bevölkerung hoch.
-- Welches Gewicht passt, hängt von der Auswertung ab:
--   interview     nur Interviewdaten (z. B. Demografie, Medikamente)
--   untersuchung  Daten aus der Untersuchung (z. B. PHQ-9)
--   nuechtern     Laborwerte der Nüchtern-Teilstichprobe (z. B. Glukose)
-- Wert 0 ist KEIN Fehlwert: Die Person gehört nicht zur jeweiligen Teilstichprobe.
-- Mehrere Zyklen zusammenfassen (2-Jahres-Gewicht / Anzahl Zyklen) erfolgt im Marts-Layer.
-- =============================================================================
WITH quelle AS (
    SELECT * FROM {{ source('nhanes_raw', 'weights') }}
)

SELECT
    -- Schlüssel
    "personen_id"::int                              AS personen_id,
    "personen_id_harmonisiert"::varchar             AS personen_id_harmonisiert,
    ROUND("erhebungszyklus")::int                   AS erhebungszyklus,

    -- Stichprobendesign (für Varianzschätzung)
    ROUND("stichprobenschicht")::int                AS stichprobenschicht,
    ROUND("psu")::int                               AS psu,

    -- 2-Jahres-Gewichte
    "gewicht_interview_2j"::float                   AS gewicht_interview_2j,
    "gewicht_untersuchung_2j"::float                AS gewicht_untersuchung_2j, -- 0 = nicht untersucht
    "gewicht_nuechtern_2j"::float                   AS gewicht_nuechtern_2j,    -- 0 = kein Laborwert / nicht nüchtern

    -- 4-Jahres-Gewichte (nur Zyklen 1-2)
    "gewicht_interview_4j"::float                   AS gewicht_interview_4j,
    "gewicht_untersuchung_4j"::float                AS gewicht_untersuchung_4j,
    "gewicht_nuechtern_4j"::float                   AS gewicht_nuechtern_4j,

    -- Zugehörigkeit zu Teilstichproben (erleichtert das Filtern)
    "gewicht_untersuchung_2j"::float > 0            AS untersucht,
    "gewicht_nuechtern_2j"::float > 0               AS in_nuechtern_stichprobe,

    -- Herkunft der Zeile
    _source_file        AS quelldatei,
    _loaded_at          AS geladen_am

FROM quelle