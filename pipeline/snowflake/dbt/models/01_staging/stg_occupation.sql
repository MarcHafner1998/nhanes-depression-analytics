-- =============================================================================
-- stg_occupation
-- Beschäftigung und Beruf, eine Zeile je Person.
--
-- Fehlcodes laut dictionary_categories:
--   7 / 9, 77 / 99, 77777 / 99999        -> Refused / Don't know
--   98 / 99 bei Branche und Berufsgruppe -> nicht codierbar / leer
-- Verfügbarkeit: Branche und Berufsgruppe nur Zyklen 4-8,
--                Arbeitszeitmodell nur Zyklus 10 (alt: Zyklen 4-6).
-- =============================================================================
WITH quelle AS (
    SELECT * FROM {{ source('nhanes_raw', 'occupation') }}
)

SELECT
    -- Schlüssel
    "personen_id"::int                      AS personen_id,
    "personen_id_harmonisiert"::varchar     AS personen_id_harmonisiert,
    ROUND("erhebungszyklus")::int           AS erhebungszyklus,

    -- Aktuelle Beschäftigung
    IFF(ROUND("beschaeftigungsstatus") IN (7, 9), NULL, ROUND("beschaeftigungsstatus"))::int                AS beschaeftigungsstatus,
    IFF(ROUND("grund_nichtbeschaeftigung") IN (77, 99), NULL, ROUND("grund_nichtbeschaeftigung"))::int      AS grund_nichtbeschaeftigung,
    IFF(ROUND("beschaeftigungsform") IN (77, 99), NULL, ROUND("beschaeftigungsform"))::int                  AS beschaeftigungsform,
    IFF(ROUND("branche_aktuell") IN (98, 99), NULL, ROUND("branche_aktuell"))::int                          AS branche_aktuell,
    IFF(ROUND("berufsgruppe_aktuell") IN (98, 99), NULL, ROUND("berufsgruppe_aktuell"))::int                AS berufsgruppe_aktuell,

    -- Arbeitszeit
    IFF(ROUND("arbeitsstunden_woche") IN (77777, 99999), NULL, ROUND("arbeitsstunden_woche"))::int          AS arbeitsstunden_woche, -- je nach Zyklus abgeschnitten, z. B. 80 = 80+
    CASE ROUND("vollzeit_35h")
        WHEN 1 THEN TRUE
        WHEN 2 THEN FALSE
    END                                                                                                     AS vollzeit_35h, -- 7 / 9 -> NULL
    IFF(ROUND("arbeitszeitmodell") IN (7, 9), NULL, ROUND("arbeitszeitmodell"))::int                                AS arbeitszeitmodell,
    IFF(ROUND("arbeitszeitmodell_alt") IN (7, 9), NULL, ROUND("arbeitszeitmodell_alt"))::int                        AS arbeitszeitmodell_alt,
    IFF(ROUND("beschaeftigungsdauer_monate") IN (77777, 99999), NULL, ROUND("beschaeftigungsdauer_monate"))::int    AS beschaeftigungsdauer_monate, -- je nach Zyklus abgeschnitten (480 bzw. 600 = und mehr)

    -- Längster Beruf
    IFF(ROUND("laengster_beruf_status") IN (7, 9), NULL, ROUND("laengster_beruf_status"))::int                              AS laengster_beruf_status,
    IFF(ROUND("laengster_beruf_branche") IN (98, 99), NULL, ROUND("laengster_beruf_branche"))::int                          AS laengster_beruf_branche,
    IFF(ROUND("laengster_beruf_berufsgruppe") IN (98, 99), NULL, ROUND("laengster_beruf_berufsgruppe"))::int                AS laengster_beruf_berufsgruppe,
    IFF(ROUND("laengste_beschaeftigung_monate") IN (77777, 99999), NULL, ROUND("laengste_beschaeftigung_monate"))::int      AS laengste_beschaeftigung_monate,

    -- Herkunft der Zeile
    _source_file        AS quelldatei,
    _loaded_at          AS geladen_am

FROM quelle