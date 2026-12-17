-- =============================================================================
-- dim_cycle
-- Erhebungszyklen im Analysezeitraum, eine Zeile je Zyklus (Zyklen 4-10, 2005-2018).
-- Zeigt zusätzlich, welche Themen in welchem Zyklus erhoben wurden.
-- =============================================================================
WITH zyklen AS (
    SELECT DISTINCT erhebungszyklus
    FROM {{ ref('int_population') }}
)

SELECT
    erhebungszyklus,
    1997 + 2 * erhebungszyklus                                          AS startjahr,
    (1997 + 2 * erhebungszyklus)::varchar || '-'
      || (1998 + 2 * erhebungszyklus)::varchar                          AS zeitraum,

    -- Verfügbarkeit von Themen
    erhebungszyklus >= 5                                                AS aktivitaet_erhoben,
    erhebungszyklus >= 8                                                AS einnahmegrund_erhoben,
    IFF(erhebungszyklus <= 8, 'Übliche Nacht', 'Arbeitstage')           AS schlaf_bezug
FROM zyklen