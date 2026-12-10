-- =============================================================================
-- int_health_profile
-- Gesundheitsprofil je Person: Selbsteinschätzung, Rauchen, BMI, Vorerkrankungen.
--
-- Fachliche Regeln:
--   BMI-Kategorie nach WHO, nur für Erwachsene ab 20
--   Raucherstatus: nie = weniger als 100 Zigaretten im Leben
--   Chronische Erkrankungen: Anzahl ärztlich diagnostizierter Erkrankungen
--   (fehlende Angaben zählen als "nein")
-- =============================================================================
WITH personen AS (
    SELECT personen_id, erhebungszyklus, alter_jahre
    FROM {{ ref('stg_demographics') }}
),

koerper AS (
    SELECT personen_id, bmi
    FROM {{ ref('stg_response') }}
),

fragebogen AS (
    SELECT *
    FROM {{ ref('stg_questionnaire') }}
)

SELECT
    p.personen_id,
    p.erhebungszyklus,

    -- Selbsteinschätzung
    CASE f.gesundheitszustand_subjektiv
        WHEN 1 THEN 'Ausgezeichnet'
        WHEN 2 THEN 'Sehr gut'
        WHEN 3 THEN 'Gut'
        WHEN 4 THEN 'Mittelmäßig'
        WHEN 5 THEN 'Schlecht'
    END                                             AS gesundheitszustand,
    f.gesundheitszustand_subjektiv                  AS gesundheitszustand_sortierung,

    -- Rauchen
    CASE
        WHEN f.mind_100_zigaretten = FALSE      THEN 'Nie geraucht'
        WHEN f.raucherstatus_aktuell = 3        THEN 'Ehemals Raucher'
        WHEN f.raucherstatus_aktuell IN (1, 2)  THEN 'Raucher'
    END                                             AS raucherstatus,
    CASE
        WHEN f.mind_100_zigaretten = FALSE      THEN 1
        WHEN f.raucherstatus_aktuell = 3        THEN 2
        WHEN f.raucherstatus_aktuell IN (1, 2)  THEN 3
    END                                             AS raucherstatus_sortierung,

    -- Körper
    CASE
        WHEN p.alter_jahre < 20 OR k.bmi IS NULL THEN NULL
        WHEN k.bmi < 18.5 THEN 'Untergewicht'
        WHEN k.bmi < 25   THEN 'Normalgewicht'
        WHEN k.bmi < 30   THEN 'Übergewicht'
        ELSE 'Adipositas'
    END                                             AS bmi_kategorie,
    CASE
        WHEN p.alter_jahre < 20 OR k.bmi IS NULL THEN NULL
        WHEN k.bmi < 18.5 THEN 1
        WHEN k.bmi < 25   THEN 2
        WHEN k.bmi < 30   THEN 3
        ELSE 4
    END                                             AS bmi_kategorie_sortierung,

    -- Vorerkrankungen (ärztlich diagnostiziert)
    f.diabetes = 1                                  AS diabetes_diagnose,
    f.bluthochdruck                                 AS bluthochdruck_diagnose,
    IFF(f.diabetes = 1, 1, 0)
      + IFF(f.bluthochdruck, 1, 0)
      + IFF(f.herzinsuffizienz, 1, 0)
      + IFF(f.koronare_herzkrankheit, 1, 0)
      + IFF(f.angina_pectoris, 1, 0)
      + IFF(f.herzinfarkt, 1, 0)
      + IFF(f.schlaganfall, 1, 0)
      + IFF(f.asthma, 1, 0)
      + IFF(f.emphysem, 1, 0)
      + IFF(f.chronische_bronchitis, 1, 0)
      + IFF(f.arthritis, 1, 0)
      + IFF(f.lebererkrankung, 1, 0)
      + IFF(f.nierenerkrankung, 1, 0)
      + IFF(f.krebserkrankung, 1, 0)                AS anzahl_chronische_erkrankungen

FROM personen p
LEFT JOIN koerper k     ON p.personen_id = k.personen_id
LEFT JOIN fragebogen f  ON p.personen_id = f.personen_id