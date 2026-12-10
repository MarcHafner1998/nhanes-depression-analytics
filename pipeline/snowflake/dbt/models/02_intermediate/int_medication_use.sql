-- =============================================================================
-- int_medication_use
-- Eingenommene Medikamente, eine Zeile je Person und Medikament (alle Zyklen).
-- Personen ohne Medikamente sind hier nicht enthalten.
--
-- Fachliche Regeln:
--   ist_antidepressivum  Arzneimittel steht im Katalog int_antidepressants
--   grund_depression     ICD-10 F32 (depressive Episode) oder F33 (rezidivierend)
--                        in einem der 3 Einnahmegründe. Erst ab Zyklus 8, davor NULL.
-- =============================================================================
WITH medikamente AS (
    SELECT *
    FROM {{ ref('stg_medications') }}
    WHERE arzneimittel_id IS NOT NULL
),

antidepressiva AS (
    SELECT arzneimittel_id
    FROM {{ ref('int_antidepressants') }}
)

SELECT
    m.personen_id,
    m.erhebungszyklus,
    m.arzneimittel_id,
    m.einnahmedauer_tage,
    a.arzneimittel_id IS NOT NULL           AS ist_antidepressivum,

    -- Einnahmegrund (ab Zyklus 8)
    m.grund_icd10_1,
    CASE
        WHEN m.erhebungszyklus < 8 THEN NULL
        ELSE COALESCE(
            m.grund_icd10_1 LIKE 'F32%' OR m.grund_icd10_1 LIKE 'F33%'
         OR m.grund_icd10_2 LIKE 'F32%' OR m.grund_icd10_2 LIKE 'F33%'
         OR m.grund_icd10_3 LIKE 'F32%' OR m.grund_icd10_3 LIKE 'F33%',
            FALSE
        )
    END                                     AS grund_depression

FROM medikamente m
LEFT JOIN antidepressiva a
    ON m.arzneimittel_id = a.arzneimittel_id