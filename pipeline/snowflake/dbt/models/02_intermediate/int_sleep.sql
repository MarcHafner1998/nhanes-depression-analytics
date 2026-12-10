-- =============================================================================
-- int_sleep
-- Schlafdauer je Person, über die Zyklen vereinheitlicht (Zyklen 4-10).
--
-- Fachliche Regeln:
--   Zyklen 4-8   übliche Schlafdauer pro Nacht (ganze Stunden, 12 = 12+)
--   Zyklen 9-10  Schlafdauer an Arbeitstagen (halbe Stunden, 14 = 14+)
--   Einheitlich bei 12 Stunden abgeschnitten, damit alle Zyklen vergleichbar sind.
--   Gruppen nach Empfehlung für Erwachsene: 7-9 Stunden
-- =============================================================================
WITH schlaf AS (
    SELECT
        personen_id,
        erhebungszyklus,
        CASE
            WHEN erhebungszyklus BETWEEN 4 AND 8 THEN schlafdauer_alt
            WHEN erhebungszyklus >= 9            THEN schlafdauer_arbeitstage
        END                                 AS schlafdauer_roh
    FROM {{ ref('stg_questionnaire') }}
    WHERE erhebungszyklus >= 4
)

SELECT
    personen_id,
    erhebungszyklus,
    LEAST(schlafdauer_roh, 12)              AS schlafdauer_stunden, -- 12 = 12+
    CASE
        WHEN schlafdauer_roh < 7  THEN 'Unter 7 Stunden'
        WHEN schlafdauer_roh <= 9 THEN '7 bis 9 Stunden'
        ELSE 'Über 9 Stunden'
    END                                     AS schlafdauer_gruppe,
    CASE
        WHEN schlafdauer_roh < 7  THEN 1
        WHEN schlafdauer_roh <= 9 THEN 2
        ELSE 3
    END                                     AS schlafdauer_gruppe_sortierung
FROM schlaf
WHERE schlafdauer_roh IS NOT NULL