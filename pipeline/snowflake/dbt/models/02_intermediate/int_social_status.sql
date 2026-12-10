-- =============================================================================
-- int_social_status
-- Sozialer Status je Person: Bildung, Einkommen, Beschäftigung, Versicherung.
--
-- Fachliche Regeln:
--   Bildung        nur für Erwachsene ab 20 erhoben (18-19 Jährige: NULL)
--   Einkommen      Verhältnis Familieneinkommen zur US-Armutsgrenze
--   Erwerbstätig   arbeitend oder mit Arbeitsplatz, aber nicht bei der Arbeit
-- =============================================================================
WITH personen AS (
    SELECT personen_id, erhebungszyklus, bildung_erwachsene, einkommen_armutsgrenze_ratio
    FROM {{ ref('stg_demographics') }}
),

beruf AS (
    SELECT personen_id, beschaeftigungsstatus
    FROM {{ ref('stg_occupation') }}
),

fragebogen AS (
    SELECT personen_id, krankenversicherung
    FROM {{ ref('stg_questionnaire') }}
)

SELECT
    p.personen_id,
    p.erhebungszyklus,

    -- Bildung
    CASE p.bildung_erwachsene
        WHEN 1 THEN 'Unter 9. Klasse'
        WHEN 2 THEN '9.-11. Klasse'
        WHEN 3 THEN 'Highschool-Abschluss'
        WHEN 4 THEN 'College ohne Abschluss'
        WHEN 5 THEN 'College-Abschluss oder höher'
    END                                             AS bildung,
    p.bildung_erwachsene                            AS bildung_sortierung,

    -- Einkommen
    p.einkommen_armutsgrenze_ratio,
    CASE
        WHEN p.einkommen_armutsgrenze_ratio IS NULL THEN NULL
        WHEN p.einkommen_armutsgrenze_ratio < 1     THEN 'Unter Armutsgrenze'
        WHEN p.einkommen_armutsgrenze_ratio < 2     THEN '1- bis 2-fach'
        WHEN p.einkommen_armutsgrenze_ratio < 4     THEN '2- bis 4-fach'
        ELSE '4-fach und mehr'
    END                                             AS einkommensgruppe,
    CASE
        WHEN p.einkommen_armutsgrenze_ratio IS NULL THEN NULL
        WHEN p.einkommen_armutsgrenze_ratio < 1     THEN 1
        WHEN p.einkommen_armutsgrenze_ratio < 2     THEN 2
        WHEN p.einkommen_armutsgrenze_ratio < 4     THEN 3
        ELSE 4
    END                                             AS einkommensgruppe_sortierung,

    -- Beschäftigung
    CASE b.beschaeftigungsstatus
        WHEN 1 THEN 'Arbeitend'
        WHEN 2 THEN 'Mit Arbeitsplatz, nicht bei der Arbeit'
        WHEN 3 THEN 'Arbeitssuchend'
        WHEN 4 THEN 'Nicht arbeitend'
    END                                             AS beschaeftigungsstatus,
    b.beschaeftigungsstatus                         AS beschaeftigungsstatus_sortierung,
    b.beschaeftigungsstatus IN (1, 2)               AS erwerbstaetig,

    -- Versicherung
    f.krankenversicherung                           AS krankenversichert

FROM personen p
LEFT JOIN beruf b       ON p.personen_id = b.personen_id
LEFT JOIN fragebogen f  ON p.personen_id = f.personen_id