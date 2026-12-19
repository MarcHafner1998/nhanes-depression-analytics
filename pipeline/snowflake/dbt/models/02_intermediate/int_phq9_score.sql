-- =============================================================================
-- int_phq9_score
-- PHQ-9-Depressionsscreening, eine Zeile je Person mit mindestens einer
-- beantworteten Frage (Zyklen 4-10).
--
-- Fachliche Regeln:
--   Score        Summe der 9 Fragen (0-27), nur wenn ALLE 9 gültig beantwortet sind
--   Schweregrad  nach Kroenke et al. (2001): 0-4 minimal, 5-9 leicht,
--                10-14 mittel, 15-19 mittelschwer, 20-27 schwer
--   Klinisch relevant    Score ab 10 (üblicher Schwellenwert für ein positives Screening).
--                        Der PHQ-9 ist ein Screening und KEINE ärztliche Diagnose.
--   phq_beeintraechtigung_alltag ist eine Zusatzfrage und zählt NICHT zum Score
-- =============================================================================
WITH fragebogen AS (
    SELECT
        personen_id,
        erhebungszyklus,
        phq_interessenverlust,
        phq_niedergeschlagenheit,
        phq_schlafprobleme,
        phq_muedigkeit,
        phq_appetit,
        phq_negative_selbstwahrnehmung,
        phq_konzentration,
        phq_psychomotorik,
        phq_suizidgedanken,
        phq_beeintraechtigung_alltag
    FROM {{ ref('stg_questionnaire') }}
    -- nur Personen mit mindestens einer beantworteten PHQ-Frage
    WHERE COALESCE(
        phq_interessenverlust, phq_niedergeschlagenheit, phq_schlafprobleme,
        phq_muedigkeit, phq_appetit, phq_negative_selbstwahrnehmung,
        phq_konzentration, phq_psychomotorik, phq_suizidgedanken
    ) IS NOT NULL
),

score AS (
    SELECT
        *,
        -- Summe wird automatisch NULL, sobald eine Frage NULL ist
        phq_interessenverlust + phq_niedergeschlagenheit + phq_schlafprobleme
          + phq_muedigkeit + phq_appetit + phq_negative_selbstwahrnehmung
          + phq_konzentration + phq_psychomotorik + phq_suizidgedanken
            AS phq_score
    FROM fragebogen
)

SELECT
    personen_id,
    erhebungszyklus,

    -- Ergebnis
    phq_score,
    phq_score IS NOT NULL                   AS phq_vollstaendig,
    CASE
        WHEN phq_score IS NULL THEN 'Unvollständig'
        WHEN phq_score <= 4    THEN 'Minimal'
        WHEN phq_score <= 9    THEN 'Leicht'
        WHEN phq_score <= 14   THEN 'Mittel'
        WHEN phq_score <= 19   THEN 'Mittelschwer'
        ELSE 'Schwer'
    END                                     AS schweregrad,
    CASE
        WHEN phq_score IS NULL THEN 6
        WHEN phq_score <= 4    THEN 1
        WHEN phq_score <= 9    THEN 2
        WHEN phq_score <= 14   THEN 3
        WHEN phq_score <= 19   THEN 4
        ELSE 5
    END                                     AS schweregrad_sortierung,
    phq_score >= 10                         AS klinisch_relevant,
    phq_suizidgedanken > 0                  AS suizidgedanken,
    phq_beeintraechtigung_alltag,

    -- Einzelfragen (0 = gar nicht ... 3 = fast jeden Tag)
    phq_interessenverlust,
    phq_niedergeschlagenheit,
    phq_schlafprobleme,
    phq_muedigkeit,
    phq_appetit,
    phq_negative_selbstwahrnehmung,
    phq_konzentration,
    phq_psychomotorik,
    phq_suizidgedanken

FROM score