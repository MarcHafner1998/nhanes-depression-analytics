-- =============================================================================
-- stg_questionnaire
-- Fragebogen, eine Zeile je Person.
-- Themen: PHQ-9, Schlaf, Gesundheitsversorgung, Aktivität, Rauchen, Alkohol,
--         Vorerkrankungen
--
-- Fehlcodes (Refused / Don't know) je Spalte laut dictionary_categories -> NULL
-- Ja/Nein-Fragen (1 = Ja, 2 = Nein) -> TRUE / FALSE
-- Viele Fragen gibt es nur in einzelnen Zyklen; dort ist der Wert sonst NULL.
-- =============================================================================
WITH quelle AS (
    SELECT * FROM {{ source('nhanes_raw', 'questionnaire') }}
)

SELECT
    -- Schlüssel
    "personen_id"::int                  AS personen_id,
    "personen_id_harmonisiert"::varchar AS personen_id_harmonisiert,
    ROUND("erhebungszyklus")::int       AS erhebungszyklus,

    -- PHQ-9 Depressionsscreening (Zyklen 4-10): 0 = gar nicht ... 3 = fast jeden Tag
    IFF(ROUND("phq_interessenverlust") IN (7, 9), NULL, ROUND("phq_interessenverlust"))::int                        AS phq_interessenverlust,
    IFF(ROUND("phq_niedergeschlagenheit") IN (7, 9), NULL, ROUND("phq_niedergeschlagenheit"))::int                  AS phq_niedergeschlagenheit,
    IFF(ROUND("phq_schlafprobleme") IN (7, 9), NULL, ROUND("phq_schlafprobleme"))::int                              AS phq_schlafprobleme,
    IFF(ROUND("phq_muedigkeit") IN (7, 9), NULL, ROUND("phq_muedigkeit"))::int                                      AS phq_muedigkeit,
    IFF(ROUND("phq_appetit") IN (7, 9), NULL, ROUND("phq_appetit"))::int                                            AS phq_appetit,
    IFF(ROUND("phq_negative_selbstwahrnehmung") IN (7, 9), NULL, ROUND("phq_negative_selbstwahrnehmung"))::int      AS phq_negative_selbstwahrnehmung,
    IFF(ROUND("phq_konzentration") IN (7, 9), NULL, ROUND("phq_konzentration"))::int                                AS phq_konzentration,
    IFF(ROUND("phq_psychomotorik") IN (7, 9), NULL, ROUND("phq_psychomotorik"))::int                                AS phq_psychomotorik,
    IFF(ROUND("phq_suizidgedanken") IN (7, 9), NULL, ROUND("phq_suizidgedanken"))::int                              AS phq_suizidgedanken,
    IFF(ROUND("phq_beeintraechtigung_alltag") IN (7, 9), NULL, ROUND("phq_beeintraechtigung_alltag"))::int          AS phq_beeintraechtigung_alltag, -- Zusatzfrage, nicht Teil des Scores

    -- Schlaf
    IFF(ROUND("schlafdauer_alt") IN (77, 99), NULL, ROUND("schlafdauer_alt"))::int                  AS schlafdauer_alt,         -- Stunden, 12 = 12+ (Zyklen 4-8)
    "schlafdauer_arbeitstage"::float                                                                AS schlafdauer_arbeitstage, -- Stunden, 2 = unter 3, 14 = 14+ (Zyklen 9-10)
    "schlafdauer_freie_tage"::float                                                                 AS schlafdauer_freie_tage,  -- wie oben (Zyklus 10)
    IFF(ROUND("schnarchen_haeufigkeit") IN (7, 9), NULL, ROUND("schnarchen_haeufigkeit"))::int      AS schnarchen_haeufigkeit,
    IFF(ROUND("atemaussetzer_schlaf") IN (7, 9), NULL, ROUND("atemaussetzer_schlaf"))::int          AS atemaussetzer_schlaf,
    CASE ROUND("schlafprobleme_arzt_berichtet") WHEN 1 THEN TRUE WHEN 2 THEN FALSE END              AS schlafprobleme_arzt_berichtet,
    CASE ROUND("schlafstoerung_diagnose_alt") WHEN 1 THEN TRUE WHEN 2 THEN FALSE END                AS schlafstoerung_diagnose_alt,
    ROUND("schlafstoerung_art_a_alt") = 1                                                           AS schlafstoerung_art_a_alt, -- Schlafapnoe (Zyklen 4-5)
    ROUND("schlafstoerung_art_b_alt") = 2                                                           AS schlafstoerung_art_b_alt, -- Insomnie
    ROUND("schlafstoerung_art_c_alt") = 3                                                           AS schlafstoerung_art_c_alt, -- Restless Legs
    ROUND("schlafstoerung_art_d_alt") = 4                                                           AS schlafstoerung_art_d_alt, -- Sonstige
    IFF(ROUND("tagesmuedigkeit") IN (7, 9), NULL, ROUND("tagesmuedigkeit"))::int                    AS tagesmuedigkeit,
    IFF(TRIM("einschlafzeit_arbeitstage") IN ('', '77777', '99999'), NULL, TRIM("einschlafzeit_arbeitstage"))   AS einschlafzeit_arbeitstage, -- Uhrzeit als Text (Zyklen 9-10)
    IFF(TRIM("aufwachzeit_arbeitstage") IN ('', '77777', '99999'), NULL, TRIM("aufwachzeit_arbeitstage"))       AS aufwachzeit_arbeitstage,
    IFF(TRIM("einschlafzeit_freie_tage") IN ('', '77777', '99999'), NULL, TRIM("einschlafzeit_freie_tage"))     AS einschlafzeit_freie_tage,
    IFF(TRIM("aufwachzeit_freie_tage") IN ('', '77777', '99999'), NULL, TRIM("aufwachzeit_freie_tage"))         AS aufwachzeit_freie_tage,

    -- Gesundheitsversorgung
    CASE ROUND("krankenversicherung") WHEN 1 THEN TRUE WHEN 2 THEN FALSE END                                AS krankenversicherung,
    CASE ROUND("zeitraum_ohne_versicherung") WHEN 1 THEN TRUE WHEN 2 THEN FALSE END                         AS zeitraum_ohne_versicherung,
    IFF(ROUND("gesundheitszustand_subjektiv") IN (7, 9), NULL, ROUND("gesundheitszustand_subjektiv"))::int  AS gesundheitszustand_subjektiv, -- 1 ausgezeichnet ... 5 schlecht
    IFF(ROUND("regelmaessige_anlaufstelle") IN (7, 9), NULL, ROUND("regelmaessige_anlaufstelle"))::int      AS regelmaessige_anlaufstelle,   -- 1 Ja, 2 Nein, 3 mehrere
    IFF(ROUND("art_anlaufstelle") IN (7, 9), NULL, ROUND("art_anlaufstelle"))::int                          AS art_anlaufstelle,
    IFF(ROUND("anzahl_arztkontakte") IN (77, 99), NULL, ROUND("anzahl_arztkontakte"))::int                  AS anzahl_arztkontakte,          -- Kategorie 0-5 (Zyklen 1-7)
    CASE ROUND("krankenhausaufenthalt") WHEN 1 THEN TRUE WHEN 2 THEN FALSE END                              AS krankenhausaufenthalt,
    CASE ROUND("kontakt_psych_fachkraft") WHEN 1 THEN TRUE WHEN 2 THEN FALSE END                            AS kontakt_psych_fachkraft,

    -- Körperliche Aktivität (Zyklen 5-10): Tage pro Woche, Dauer in Minuten pro Tag
    CASE ROUND("arbeit_intensiv") WHEN 1 THEN TRUE WHEN 2 THEN FALSE END                                        AS arbeit_intensiv,
    IFF(ROUND("arbeit_intensiv_tage") IN (77, 99), NULL, ROUND("arbeit_intensiv_tage"))::int                    AS arbeit_intensiv_tage,
    IFF(ROUND("arbeit_intensiv_dauer") IN (7777, 9999), NULL, ROUND("arbeit_intensiv_dauer"))::int              AS arbeit_intensiv_dauer,
    CASE ROUND("arbeit_moderat") WHEN 1 THEN TRUE WHEN 2 THEN FALSE END                                         AS arbeit_moderat,
    IFF(ROUND("arbeit_moderat_tage") IN (77, 99), NULL, ROUND("arbeit_moderat_tage"))::int                      AS arbeit_moderat_tage,
    IFF(ROUND("arbeit_moderat_dauer") IN (7777, 9999), NULL, ROUND("arbeit_moderat_dauer"))::int                AS arbeit_moderat_dauer,
    CASE ROUND("aktive_fortbewegung") WHEN 1 THEN TRUE WHEN 2 THEN FALSE END                                    AS aktive_fortbewegung,
    IFF(ROUND("aktive_fortbewegung_tage") IN (77, 99), NULL, ROUND("aktive_fortbewegung_tage"))::int            AS aktive_fortbewegung_tage,
    IFF(ROUND("aktive_fortbewegung_dauer") IN (7777, 9999), NULL, ROUND("aktive_fortbewegung_dauer"))::int      AS aktive_fortbewegung_dauer,
    CASE ROUND("freizeit_intensiv") WHEN 1 THEN TRUE WHEN 2 THEN FALSE END                                      AS freizeit_intensiv,
    IFF(ROUND("freizeit_intensiv_tage") IN (77, 99), NULL, ROUND("freizeit_intensiv_tage"))::int                AS freizeit_intensiv_tage,
    IFF(ROUND("freizeit_intensiv_dauer") IN (7777, 9999), NULL, ROUND("freizeit_intensiv_dauer"))::int          AS freizeit_intensiv_dauer,
    CASE ROUND("freizeit_moderat") WHEN 1 THEN TRUE WHEN 2 THEN FALSE END                                       AS freizeit_moderat,
    IFF(ROUND("freizeit_moderat_tage") IN (77, 99), NULL, ROUND("freizeit_moderat_tage"))::int                  AS freizeit_moderat_tage,
    IFF(ROUND("freizeit_moderat_dauer") IN (7777, 9999), NULL, ROUND("freizeit_moderat_dauer"))::int            AS freizeit_moderat_dauer,
    IFF(ROUND("sitzen_minuten_pro_tag") IN (7777, 9999), NULL, ROUND("sitzen_minuten_pro_tag"))::int            AS sitzen_minuten_pro_tag,

    -- Rauchen
    CASE ROUND("mind_100_zigaretten") WHEN 1 THEN TRUE WHEN 2 THEN FALSE END                    AS mind_100_zigaretten,
    IFF(ROUND("raucherstatus_aktuell") IN (7, 9), NULL, ROUND("raucherstatus_aktuell"))::int    AS raucherstatus_aktuell, -- 1 täglich, 2 manchmal, 3 gar nicht
    IFF(ROUND("alter_rauchbeginn") IN (777, 999), NULL, ROUND("alter_rauchbeginn"))::int        AS alter_rauchbeginn,     -- 0 = nie regelmäßig, 80/85 = 80+/85+
    IFF(ROUND("rauchtage_30_tage") IN (77, 99), NULL, ROUND("rauchtage_30_tage"))::int          AS rauchtage_30_tage,
    IFF(ROUND("zigaretten_pro_tag") IN (777, 999), NULL, ROUND("zigaretten_pro_tag"))::int      AS zigaretten_pro_tag,    -- 95 = 95+

    -- Alkohol
    CASE ROUND("mind_12_drinks_jahr_alt") WHEN 1 THEN TRUE WHEN 2 THEN FALSE END                                AS mind_12_drinks_jahr_alt,
    CASE ROUND("mind_12_drinks_leben") WHEN 1 THEN TRUE WHEN 2 THEN FALSE END                                   AS mind_12_drinks_leben,
    IFF(ROUND("alkohol_haeufigkeit") IN (777, 999), NULL, ROUND("alkohol_haeufigkeit"))::int                    AS alkohol_haeufigkeit,
    IFF(ROUND("alkohol_haeufigkeit_einheit") IN (7, 9), NULL, ROUND("alkohol_haeufigkeit_einheit"))::int        AS alkohol_haeufigkeit_einheit,   -- 1 Woche, 2 Monat, 3 Jahr
    IFF(ROUND("alkohol_haeufigkeit_kategorie") IN (77, 99), NULL, ROUND("alkohol_haeufigkeit_kategorie"))::int  AS alkohol_haeufigkeit_kategorie, -- nur Zyklus 10
    IFF(ROUND("drinks_pro_trinktag") IN (77, 99, 777, 999), NULL, ROUND("drinks_pro_trinktag"))::int            AS drinks_pro_trinktag,           -- 15 = 15+
    IFF(ROUND("alkohol_exzess_haeufigkeit") IN (777, 999), NULL, ROUND("alkohol_exzess_haeufigkeit"))::int      AS alkohol_exzess_haeufigkeit,
    IFF(ROUND("alkohol_exzess_einheit") IN (7, 9), NULL, ROUND("alkohol_exzess_einheit"))::int                  AS alkohol_exzess_einheit,

    -- Vorerkrankungen
    IFF(ROUND("diabetes") IN (7, 9), NULL, ROUND("diabetes"))::int                  AS diabetes, -- 1 Ja, 2 Nein, 3 grenzwertig
    CASE ROUND("praediabetes") WHEN 1 THEN TRUE WHEN 2 THEN FALSE END               AS praediabetes,
    CASE ROUND("bluthochdruck") WHEN 1 THEN TRUE WHEN 2 THEN FALSE END              AS bluthochdruck,
    CASE ROUND("cholesterin_erhoeht") WHEN 1 THEN TRUE WHEN 2 THEN FALSE END        AS cholesterin_erhoeht,
    CASE ROUND("asthma") WHEN 1 THEN TRUE WHEN 2 THEN FALSE END                     AS asthma,
    CASE ROUND("arthritis") WHEN 1 THEN TRUE WHEN 2 THEN FALSE END                  AS arthritis,
    CASE ROUND("herzinsuffizienz") WHEN 1 THEN TRUE WHEN 2 THEN FALSE END           AS herzinsuffizienz,
    CASE ROUND("koronare_herzkrankheit") WHEN 1 THEN TRUE WHEN 2 THEN FALSE END     AS koronare_herzkrankheit,
    CASE ROUND("angina_pectoris") WHEN 1 THEN TRUE WHEN 2 THEN FALSE END            AS angina_pectoris,
    CASE ROUND("herzinfarkt") WHEN 1 THEN TRUE WHEN 2 THEN FALSE END                AS herzinfarkt,
    CASE ROUND("schlaganfall") WHEN 1 THEN TRUE WHEN 2 THEN FALSE END               AS schlaganfall,
    CASE ROUND("emphysem") WHEN 1 THEN TRUE WHEN 2 THEN FALSE END                   AS emphysem,
    CASE ROUND("chronische_bronchitis") WHEN 1 THEN TRUE WHEN 2 THEN FALSE END      AS chronische_bronchitis,
    CASE ROUND("lebererkrankung") WHEN 1 THEN TRUE WHEN 2 THEN FALSE END            AS lebererkrankung,
    CASE ROUND("krebserkrankung") WHEN 1 THEN TRUE WHEN 2 THEN FALSE END            AS krebserkrankung,
    CASE ROUND("nierenerkrankung") WHEN 1 THEN TRUE WHEN 2 THEN FALSE END           AS nierenerkrankung,

    -- Herkunft der Zeile
    _source_file        AS quelldatei,
    _loaded_at          AS geladen_am

FROM quelle