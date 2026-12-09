-- =============================================================================
-- stg_dictionary_drug_codes
-- Arzneimittel mit Klassifikation (Multum), eine Zeile je Arzneimittel.
-- Jedes Arzneimittel hat bis zu 4 Klassen, jeweils in 3 Ebenen:
--   Hauptklasse   (z. B. CENTRAL NERVOUS SYSTEM AGENTS)
--   Unterklasse   (z. B. 249 = ANTIDEPRESSANTS)
--   Detailklasse  (z. B. SSRI ANTIDEPRESSANTS)
-- Die RXD-Spalten heißen in RAW wie bei der CDC (Großbuchstaben), daher ohne
-- Anführungszeichen.
-- =============================================================================
WITH quelle AS (
    SELECT * FROM {{ source('nhanes_raw', 'dictionary_drug_codes') }}
)

SELECT
    -- Arzneimittel
    TRIM("arzneimittel_id")         AS arzneimittel_id,
    TRIM("arzneimittel_name")       AS arzneimittel_name,
    RXDINGFL = 2                    AS mehrere_wirkstoffe, -- 1 = ein Wirkstoff, 2 = mehrere

    -- Klasse 1
    RXDDCI1A::int                   AS klasse1_haupt_id,
    RXDDCN1A                        AS klasse1_haupt_name,
    RXDDCI1B::int                   AS klasse1_unter_id,
    RXDDCN1B                        AS klasse1_unter_name,
    RXDDCI1C::int                   AS klasse1_detail_id,
    RXDDCN1C                        AS klasse1_detail_name,

    -- Klasse 2
    RXDDCI2A::int                   AS klasse2_haupt_id,
    RXDDCN2A                        AS klasse2_haupt_name,
    RXDDCI2B::int                   AS klasse2_unter_id,
    RXDDCN2B                        AS klasse2_unter_name,
    RXDDCI2C::int                   AS klasse2_detail_id,
    RXDDCN2C                        AS klasse2_detail_name,

    -- Klasse 3
    RXDDCI3A::int                   AS klasse3_haupt_id,
    RXDDCN3A                        AS klasse3_haupt_name,
    RXDDCI3B::int                   AS klasse3_unter_id,
    RXDDCN3B                        AS klasse3_unter_name,
    RXDDCI3C::int                   AS klasse3_detail_id,
    RXDDCN3C                        AS klasse3_detail_name,

    -- Klasse 4
    RXDDCI4A::int                   AS klasse4_haupt_id,
    RXDDCN4A                        AS klasse4_haupt_name,
    RXDDCI4B::int                   AS klasse4_unter_id,
    RXDDCN4B                        AS klasse4_unter_name,
    RXDDCI4C::int                   AS klasse4_detail_id,
    RXDDCN4C                        AS klasse4_detail_name,

    -- Herkunft der Zeile
    _source_file                    AS quelldatei,
    _loaded_at                      AS geladen_am

FROM quelle