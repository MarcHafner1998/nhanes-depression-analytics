-- =============================================================================
-- dim_person
-- Merkmale je Person zum Filtern und Gruppieren, eine Zeile je Person der
-- Grundgesamtheit (18+, Zyklen 4-10, untersucht).
--
-- Enthält nur Kategorien (Text + Sortierspalte für Power BI), keine Messwerte.
-- Messwerte stehen in fct_phq9_screening.
-- Symptomschwere und Versorgung stehen bewusst hier: So filtern sie in
-- Power BI auch fct_medication, ohne bidirektionale Beziehungen.
--
-- Versorgung kombiniert zwei Zeiträume:
--   Antidepressiva     Einnahme in den letzten 30 Tagen
--   Fachkraft          Kontakt zu einer psychischen Fachkraft in den letzten 12 Monaten
-- =============================================================================
WITH population AS (
    SELECT personen_id, erhebungszyklus
    FROM {{ ref('int_population') }}
),

demografie AS (
    SELECT personen_id, geschlecht, alter_jahre, ethnische_gruppe, familienstand
    FROM {{ ref('stg_demographics') }}
),

antidepressiva AS (
    SELECT DISTINCT personen_id
    FROM {{ ref('int_medication_use') }}
    WHERE ist_antidepressivum
),

versorgung AS (
    SELECT personen_id, kontakt_psych_fachkraft
    FROM {{ ref('stg_questionnaire') }}
)

SELECT
    p.personen_id,

    -- Demografie
    CASE d.geschlecht
        WHEN 1 THEN 'Männlich'
        WHEN 2 THEN 'Weiblich'
    END                                                     AS geschlecht,
    d.alter_jahre,
    CASE
        WHEN d.alter_jahre < 30 THEN '18-29'
        WHEN d.alter_jahre < 45 THEN '30-44'
        WHEN d.alter_jahre < 65 THEN '45-64'
        WHEN d.alter_jahre < 80 THEN '65-79'
        ELSE '80+'
    END                                                     AS altersgruppe,
    CASE
        WHEN d.alter_jahre < 30 THEN 1
        WHEN d.alter_jahre < 45 THEN 2
        WHEN d.alter_jahre < 65 THEN 3
        WHEN d.alter_jahre < 80 THEN 4
        ELSE 5
    END                                                     AS altersgruppe_sortierung,
    CASE d.ethnische_gruppe
        WHEN 1 THEN 'Mexikanisch-amerikanisch'
        WHEN 2 THEN 'Andere hispanisch'
        WHEN 3 THEN 'Nicht-hispanisch weiß'
        WHEN 4 THEN 'Nicht-hispanisch schwarz'
        WHEN 5 THEN 'Andere / mehrere'
    END                                                     AS ethnische_gruppe,
    d.ethnische_gruppe                                      AS ethnische_gruppe_sortierung,
    CASE d.familienstand
        WHEN 1 THEN 'Verheiratet'
        WHEN 2 THEN 'Verwitwet'
        WHEN 3 THEN 'Geschieden'
        WHEN 4 THEN 'Getrennt lebend'
        WHEN 5 THEN 'Nie verheiratet'
        WHEN 6 THEN 'In Partnerschaft lebend'
    END                                                     AS familienstand,
    d.familienstand                                         AS familienstand_sortierung,

    -- Sozialer Status
    s.bildung,
    s.bildung_sortierung,
    s.einkommensgruppe,
    s.einkommensgruppe_sortierung,
    s.beschaeftigungsstatus,
    s.beschaeftigungsstatus_sortierung,
    s.erwerbstaetig,
    s.krankenversichert,

    -- Lebensstil
    h.raucherstatus,
    h.raucherstatus_sortierung,
    akt.aktivitaetsniveau,
    akt.aktivitaetsniveau_sortierung,
    akt.who_empfehlung_erfuellt,
    sl.schlafdauer_gruppe,
    sl.schlafdauer_gruppe_sortierung,

    -- Körperliche Gesundheit
    h.gesundheitszustand,
    h.gesundheitszustand_sortierung,
    h.bmi_kategorie,
    h.bmi_kategorie_sortierung,
    bd.blutdruck_erhoeht,
    h.diabetes_diagnose,
    h.bluthochdruck_diagnose,
    h.anzahl_chronische_erkrankungen,
    CASE
        WHEN h.anzahl_chronische_erkrankungen = 0 THEN 'Keine'
        WHEN h.anzahl_chronische_erkrankungen = 1 THEN '1'
        WHEN h.anzahl_chronische_erkrankungen = 2 THEN '2'
        ELSE '3 und mehr'
    END                                                     AS chronische_erkrankungen_gruppe,
    LEAST(h.anzahl_chronische_erkrankungen, 3)              AS chronische_erkrankungen_gruppe_sortierung,

    -- Psychische Gesundheit (PHQ-9 ist ein Screening, keine Diagnose)
    COALESCE(phq.schweregrad, 'Nicht erhoben')              AS phq_schweregrad,
    COALESCE(phq.schweregrad_sortierung, 7)                 AS phq_schweregrad_sortierung,
    phq.klinisch_relevant,

    -- Versorgung
    ad.personen_id IS NOT NULL                              AS nimmt_antidepressiva,
    v.kontakt_psych_fachkraft,
    CASE
        WHEN ad.personen_id IS NOT NULL AND v.kontakt_psych_fachkraft THEN 'Beides'
        WHEN ad.personen_id IS NOT NULL                              THEN 'Nur Antidepressiva'
        WHEN v.kontakt_psych_fachkraft                               THEN 'Nur Fachkraft'
        ELSE 'Keine'
    END                                                     AS versorgung,
    CASE
        WHEN ad.personen_id IS NOT NULL AND v.kontakt_psych_fachkraft THEN 4
        WHEN ad.personen_id IS NOT NULL                              THEN 2
        WHEN v.kontakt_psych_fachkraft                               THEN 3
        ELSE 1
    END                                                     AS versorgung_sortierung

FROM population p
LEFT JOIN demografie d                          ON p.personen_id = d.personen_id
LEFT JOIN {{ ref('int_social_status') }} s      ON p.personen_id = s.personen_id
LEFT JOIN {{ ref('int_health_profile') }} h     ON p.personen_id = h.personen_id
LEFT JOIN {{ ref('int_physical_activity') }} akt ON p.personen_id = akt.personen_id
LEFT JOIN {{ ref('int_sleep') }} sl             ON p.personen_id = sl.personen_id
LEFT JOIN {{ ref('int_blood_pressure') }} bd    ON p.personen_id = bd.personen_id
LEFT JOIN {{ ref('int_phq9_score') }} phq       ON p.personen_id = phq.personen_id
LEFT JOIN antidepressiva ad                     ON p.personen_id = ad.personen_id
LEFT JOIN versorgung v                          ON p.personen_id = v.personen_id