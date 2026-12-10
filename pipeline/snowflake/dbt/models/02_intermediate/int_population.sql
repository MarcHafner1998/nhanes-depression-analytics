-- =============================================================================
-- int_population
-- Grundgesamtheit aller Auswertungen, eine Zeile je Person.
--   Zyklen 4-10 (2005-2018)   nur hier wurde der PHQ-9 erhoben
--   Alter ab 18               der PHQ-9 wird nur Erwachsenen gestellt
--   untersucht                PHQ-9 ist Teil der Untersuchung (Gewicht > 0)
--
-- gewicht_phq = Untersuchungsgewicht / 7 (Anzahl zusammengefasster Zyklen),
-- NHANES-Vorgabe für Auswertungen über mehrere Zyklen. Der feste Teiler ändert
-- Prozentwerte nicht, nur hochgerechnete Personenzahlen.
-- =============================================================================
WITH personen AS (
    SELECT personen_id, erhebungszyklus, alter_jahre
    FROM {{ ref('stg_demographics') }}
),

gewichte AS (
    SELECT personen_id, untersucht, gewicht_untersuchung_2j, stichprobenschicht, psu
    FROM {{ ref('stg_weights') }}
)

SELECT
    p.personen_id,
    p.erhebungszyklus,
    g.gewicht_untersuchung_2j / 7   AS gewicht_phq,
    g.stichprobenschicht,
    g.psu
FROM personen p
INNER JOIN gewichte g
    ON p.personen_id = g.personen_id
WHERE p.erhebungszyklus BETWEEN 4 AND 10
  AND p.alter_jahre >= 18
  AND g.untersucht