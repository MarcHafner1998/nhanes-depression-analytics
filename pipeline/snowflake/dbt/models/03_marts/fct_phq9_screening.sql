-- =============================================================================
-- fct_phq9_screening
-- Messwerte je Person der Grundgesamtheit (18+, Zyklen 4-10, untersucht).
-- Eine Zeile je Person; Kategorien zum Filtern stehen in dim_person.
--
-- Für gewichtete Anteile in Power BI:
--   klinisch_relevant_ja ist 0/1 (NULL bei unvollständigem PHQ-9), daher
--   gewichteter Anteil = SUM(gewicht_phq * klinisch_relevant_ja) / SUM(gewicht_phq)
--   über alle Zeilen mit phq_vollstaendig = TRUE.
-- PHQ-9 ab 10 = klinisch relevante Symptomatik, keine ärztliche Diagnose.
-- =============================================================================

WITH population AS (
    SELECT *
    FROM {{ ref('int_population') }}
),

koerper AS (
    SELECT *
    FROM {{ ref('stg_response') }}
),

fragebogen AS (
    SELECT personen_id, zigaretten_pro_tag, drinks_pro_trinktag
    FROM {{ ref('stg_questionnaire') }}
)

SELECT
    -- Schlüssel
    p.personen_id,
    p.erhebungszyklus,

    -- Stichprobe
    p.gewicht_phq,
    p.psu,
    p.stichprobenschicht,

    -- PHQ-9
    phq.phq_score,
    COALESCE(phq.phq_vollstaendig, FALSE)                                   AS phq_vollstaendig,
    IFF(phq.phq_score IS NULL, NULL, IFF(phq.phq_score >= 10, 1, 0))       AS klinisch_relevant_ja,
    IFF(phq.phq_score IS NULL, NULL, IFF(phq.suizidgedanken, 1, 0))         AS suizidgedanken_ja,
    phq.phq_beeintraechtigung_alltag,
    phq.phq_interessenverlust,
    phq.phq_niedergeschlagenheit,
    phq.phq_schlafprobleme,
    phq.phq_muedigkeit,
    phq.phq_appetit,
    phq.phq_negative_selbstwahrnehmung,
    phq.phq_konzentration,
    phq.phq_psychomotorik,
    phq.phq_suizidgedanken,

    -- Schlaf und Aktivität
    sl.schlafdauer_stunden,
    akt.aktivitaet_min_woche_aequivalent                    AS aktivitaet_minuten_woche,
    akt.sitzen_minuten_pro_tag,

    -- Körper und Blutdruck
    k.bmi,
    k.bauchumfang_cm,
    bd.blutdruck_sys_mittel                                 AS blutdruck_sys,
    bd.blutdruck_dia_mittel                                 AS blutdruck_dia,

    -- Labor (Verfügbarkeit je nach Zyklus unterschiedlich)
    k.hba1c,
    k.cholesterin_gesamt,
    k.cholesterin_hdl,
    k.crp,
    k.crp_hochsensitiv,
    k.vitamin_d,
    k.tsh,

    -- Rauchen und Alkohol
    f.zigaretten_pro_tag,
    f.drinks_pro_trinktag

FROM population p
LEFT JOIN {{ ref('int_phq9_score') }} phq           ON p.personen_id = phq.personen_id
LEFT JOIN {{ ref('int_sleep') }} sl                 ON p.personen_id = sl.personen_id
LEFT JOIN {{ ref('int_physical_activity') }} akt    ON p.personen_id = akt.personen_id
LEFT JOIN {{ ref('int_blood_pressure') }} bd        ON p.personen_id = bd.personen_id
LEFT JOIN koerper k                                 ON p.personen_id = k.personen_id
LEFT JOIN fragebogen f                              ON p.personen_id = f.personen_id