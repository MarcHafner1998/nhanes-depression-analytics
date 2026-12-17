-- =============================================================================
-- dim_drug
-- Arzneimittel, eine Zeile je Arzneimittel aus dem NHANES-Katalog (Multum).
-- Klassen aus der ersten Klassifikation; Antidepressiva mit Wirkstoffgruppe.
-- =============================================================================
WITH katalog AS (
    SELECT *
    FROM {{ ref('stg_dictionary_drug_codes') }}
),

antidepressiva AS (
    SELECT arzneimittel_id, antidepressiva_gruppe
    FROM {{ ref('int_antidepressants') }}
)

SELECT
    k.arzneimittel_id,
    k.arzneimittel_name,
    k.mehrere_wirkstoffe,
    k.klasse1_haupt_name                                        AS hauptklasse,
    k.klasse1_unter_name                                        AS unterklasse,

    -- Antidepressiva
    a.arzneimittel_id IS NOT NULL                               AS ist_antidepressivum,
    COALESCE(a.antidepressiva_gruppe, 'Kein Antidepressivum')   AS antidepressiva_gruppe

FROM katalog k
LEFT JOIN antidepressiva a
    ON k.arzneimittel_id = a.arzneimittel_id