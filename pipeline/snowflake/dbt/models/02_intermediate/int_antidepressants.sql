-- =============================================================================
-- int_antidepressants
-- Katalog der Antidepressiva, eine Zeile je Arzneimittel.
--
-- Fachliche Regeln:
--   Antidepressivum = Multum-Unterklasse 249 (ANTIDEPRESSANTS) in einer der 4 Klassen
--   Ausgenommen:
--     d00976 Selegilin   vor allem als Parkinson-Mittel eingesetzt
--     a70010 Serotonin   Nahrungsergänzung, kein Arzneimittel im engeren Sinn
--   Wirkstoffgruppe aus der Detailklasse (z. B. SSRI ANTIDEPRESSANTS -> SSRI)
-- =============================================================================
WITH antidepressiva AS (
    SELECT
        arzneimittel_id,
        arzneimittel_name,
        CASE
            WHEN klasse1_unter_id = 249 THEN klasse1_detail_name
            WHEN klasse2_unter_id = 249 THEN klasse2_detail_name
            WHEN klasse3_unter_id = 249 THEN klasse3_detail_name
            WHEN klasse4_unter_id = 249 THEN klasse4_detail_name
        END                                 AS detailklasse
    FROM {{ ref('stg_dictionary_drug_codes') }}
    WHERE 249 IN (klasse1_unter_id, klasse2_unter_id, klasse3_unter_id, klasse4_unter_id)
      AND arzneimittel_id NOT IN ('d00976', 'a70010')
)

SELECT
    arzneimittel_id,
    arzneimittel_name,
    detailklasse,
    CASE
        WHEN detailklasse LIKE '%SSRI%'         THEN 'SSRI'
        WHEN detailklasse LIKE '%SNRI%'         THEN 'SNRI'
        WHEN detailklasse LIKE '%TRICYCLIC%'    THEN 'Trizyklisch'
        WHEN detailklasse LIKE '%TETRACYCLIC%'  THEN 'Tetrazyklisch'
        WHEN detailklasse LIKE '%MONOAMINE%'    THEN 'MAO-Hemmer'
        WHEN detailklasse LIKE '%PHENYLPIPER%'  THEN 'Phenylpiperazine'
        ELSE 'Sonstige'
    END                                     AS antidepressiva_gruppe
FROM antidepressiva