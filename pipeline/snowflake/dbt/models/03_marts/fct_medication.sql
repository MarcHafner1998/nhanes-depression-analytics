-- =============================================================================
-- fct_medication
-- Eingenommene Medikamente, eine Zeile je Person und Medikament.
-- Nur Personen der Grundgesamtheit (18+, Zyklen 4-10, untersucht).
-- Name, Klasse und Wirkstoffgruppe stehen in dim_drug.
-- =============================================================================
WITH population AS (
    SELECT personen_id
    FROM {{ ref('int_population') }}
)

SELECT
    m.personen_id,
    m.erhebungszyklus,
    m.arzneimittel_id,
    m.einnahmedauer_tage,
    m.ist_antidepressivum,
    m.grund_depression,
    m.grund_icd10_1
FROM {{ ref('int_medication_use') }} m
INNER JOIN population p
    ON m.personen_id = p.personen_id