-- =============================================================================
-- stg_dictionary_categories
-- Bedeutung der Antwortcodes, eine Zeile je Variable, Zyklus und Code.
--
-- Bereinigung:
--   HTML-Zeichen umwandeln (Makro html_decode)
--   Zeilen ohne Code entfernen
--   Arzneimittel-Codelisten entfernen (dafür ist dictionary_drug_codes zuständig)
--   Zeilen entfernen, deren Bedeutung ein Variablenname ist
-- =============================================================================
WITH quelle AS (
    SELECT * FROM {{ source('nhanes_raw', 'dictionary_categories') }}
),

bereinigt AS (
    SELECT
        "spalte_neu"                            AS spalte,
        "variable"                              AS nhanes_variable,
        ROUND("erhebungszyklus")::int           AS erhebungszyklus,
        "datei"                                 AS nhanes_datei,
        {{ html_decode('"code"') }}             AS code,
        {{ html_decode('"bedeutung"') }}        AS bedeutung,
        _source_file                            AS quelldatei,
        _loaded_at                              AS geladen_am
    FROM quelle
    WHERE "spalte_neu" NOT IN ('arzneimittel_id', 'anzahl_medikamente')
)

SELECT DISTINCT *
FROM bereinigt
WHERE code <> ''
  AND code <> bedeutung
  AND NOT REGEXP_LIKE(bedeutung, '[A-Z]{3}[0-9]{2,3}[A-Z]?')