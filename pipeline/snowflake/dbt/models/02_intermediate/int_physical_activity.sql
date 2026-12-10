-- =============================================================================
-- int_physical_activity
-- Körperliche Aktivität je Person (Zyklen 5-10, nur wer Fragen zur Aktivität hat).
--
-- Fachliche Regeln:
--   Minuten pro Woche = Tage pro Woche x Minuten pro Tag
--   Aktivität "Nein"                               -> 0 Minuten (nicht NULL)
--   Aktivität "Ja", aber Tage oder Dauer fehlen    -> NULL
--   WHO-Empfehlung: mindestens 150 Minuten moderate Aktivität pro Woche;
--   intensive Minuten zählen doppelt (moderat-äquivalente Minuten)
-- =============================================================================
WITH aktivitaet AS (
    SELECT
        personen_id,
        erhebungszyklus,
        IFF(arbeit_intensiv = FALSE, 0, arbeit_intensiv_tage * arbeit_intensiv_dauer)                   AS arbeit_intensiv_min_woche,
        IFF(arbeit_moderat = FALSE, 0, arbeit_moderat_tage * arbeit_moderat_dauer)                      AS arbeit_moderat_min_woche,
        IFF(aktive_fortbewegung = FALSE, 0, aktive_fortbewegung_tage * aktive_fortbewegung_dauer)       AS fortbewegung_min_woche,
        IFF(freizeit_intensiv = FALSE, 0, freizeit_intensiv_tage * freizeit_intensiv_dauer)             AS freizeit_intensiv_min_woche,
        IFF(freizeit_moderat = FALSE, 0, freizeit_moderat_tage * freizeit_moderat_dauer)                AS freizeit_moderat_min_woche,
        sitzen_minuten_pro_tag
    FROM {{ ref('stg_questionnaire') }}
    WHERE erhebungszyklus >= 5
      AND COALESCE(arbeit_intensiv, arbeit_moderat, aktive_fortbewegung, freizeit_intensiv, freizeit_moderat) IS NOT NULL
),

gesamt AS (
    SELECT
        *,
        -- NULL, sobald ein Teil fehlt
        arbeit_moderat_min_woche + fortbewegung_min_woche + freizeit_moderat_min_woche
          + 2 * (arbeit_intensiv_min_woche + freizeit_intensiv_min_woche)
            AS aktivitaet_min_woche_aequivalent
    FROM aktivitaet
)

SELECT
    *,
    aktivitaet_min_woche_aequivalent >= 150         AS who_empfehlung_erfuellt,
    CASE
        WHEN aktivitaet_min_woche_aequivalent IS NULL THEN NULL
        WHEN aktivitaet_min_woche_aequivalent = 0     THEN 'Inaktiv'
        WHEN aktivitaet_min_woche_aequivalent < 150   THEN 'Unzureichend aktiv'
        ELSE 'Ausreichend aktiv'
    END                                             AS aktivitaetsniveau,
    CASE
        WHEN aktivitaet_min_woche_aequivalent IS NULL THEN NULL
        WHEN aktivitaet_min_woche_aequivalent = 0     THEN 1
        WHEN aktivitaet_min_woche_aequivalent < 150   THEN 2
        ELSE 3
    END                                             AS aktivitaetsniveau_sortierung
FROM gesamt