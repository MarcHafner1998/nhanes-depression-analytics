-- =============================================================================
-- int_blood_pressure
-- Blutdruck je Person: Mittelwert aller vorhandenen Messungen.
--
-- Fachliche Regeln:
--   Mittelwert über die Messungen 1-4, fehlende Messungen werden ignoriert
--   Erhöhter Blutdruck laut Messung: systolisch >= 130 oder diastolisch >= 80
-- =============================================================================
WITH messungen AS (
    SELECT personen_id, erhebungszyklus, blutdruck_sys_1 AS sys, blutdruck_dia_1 AS dia
    FROM {{ ref('stg_response') }}

    UNION ALL

    SELECT personen_id, erhebungszyklus, blutdruck_sys_2, blutdruck_dia_2
    FROM {{ ref('stg_response') }}

    UNION ALL

    SELECT personen_id, erhebungszyklus, blutdruck_sys_3, blutdruck_dia_3
    FROM {{ ref('stg_response') }}

    UNION ALL

    SELECT personen_id, erhebungszyklus, blutdruck_sys_4, blutdruck_dia_4
    FROM {{ ref('stg_response') }}
),

mittelwerte AS (
    SELECT
        personen_id,
        erhebungszyklus,
        AVG(sys)        AS blutdruck_sys_mittel,
        AVG(dia)        AS blutdruck_dia_mittel
    FROM messungen
    GROUP BY personen_id, erhebungszyklus
)

SELECT
    personen_id,
    erhebungszyklus,
    ROUND(blutdruck_sys_mittel, 1)                              AS blutdruck_sys_mittel,
    ROUND(blutdruck_dia_mittel, 1)                              AS blutdruck_dia_mittel,
    blutdruck_sys_mittel >= 130 OR blutdruck_dia_mittel >= 80   AS blutdruck_erhoeht
FROM mittelwerte
WHERE blutdruck_sys_mittel IS NOT NULL
   OR blutdruck_dia_mittel IS NOT NULL