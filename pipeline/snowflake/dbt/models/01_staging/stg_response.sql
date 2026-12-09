-- =============================================================================
-- stg_response
-- Körpermaße, Blutdruck und Laborwerte, eine Zeile je Person.
--
-- Messwerte haben keine Fehlcodes; fehlende Messungen sind leer (NULL).
-- Diastolischer Blutdruck 0 bedeutet "nicht messbar" und wird zu NULL.
-- Viele Laborwerte gibt es nur in einzelnen Zyklen; dort ist der Wert sonst NULL.
-- =============================================================================
WITH quelle AS (
    SELECT * FROM {{ source('nhanes_raw', 'response') }}
)

SELECT
    -- Schlüssel
    "personen_id"::int                      AS personen_id,
    "personen_id_harmonisiert"::varchar     AS personen_id_harmonisiert,
    ROUND("erhebungszyklus")::int           AS erhebungszyklus,

    -- Körpermaße (cm, kg)
    "gewicht_kg"::float                     AS gewicht_kg,
    "groesse_cm"::float                     AS groesse_cm,
    "bmi"::float                            AS bmi,
    "bauchumfang_cm"::float                 AS bauchumfang_cm,
    "hueftumfang_cm"::float                 AS hueftumfang_cm,
    "oberarmlaenge_cm"::float               AS oberarmlaenge_cm,
    "oberarmumfang_cm"::float               AS oberarmumfang_cm,
    "oberschenkellaenge_cm"::float          AS oberschenkellaenge_cm,
    "oberschenkelumfang_cm"::float          AS oberschenkelumfang_cm,

    -- Blutdruck (mmHg, bis zu 4 Messungen) und Puls
    "blutdruck_sys_1"::float                AS blutdruck_sys_1,
    "blutdruck_sys_2"::float                AS blutdruck_sys_2,
    "blutdruck_sys_3"::float                AS blutdruck_sys_3,
    "blutdruck_sys_4"::float                AS blutdruck_sys_4,
    NULLIF("blutdruck_dia_1"::float, 0)     AS blutdruck_dia_1, -- 0 = nicht messbar -> NULL
    NULLIF("blutdruck_dia_2"::float, 0)     AS blutdruck_dia_2,
    NULLIF("blutdruck_dia_3"::float, 0)     AS blutdruck_dia_3,
    NULLIF("blutdruck_dia_4"::float, 0)     AS blutdruck_dia_4,
    "puls"::float                           AS puls,
    CASE ROUND("puls_regelmaessigkeit") WHEN 1 THEN TRUE WHEN 2 THEN FALSE END      AS puls_regelmaessigkeit, -- TRUE = regelmäßig

    -- Blutzucker und Blutfette (mg/dL, HbA1c in %)
    "hba1c"::float                          AS hba1c,
    "glukose_nuechtern"::float              AS glukose_nuechtern,
    "insulin_nuechtern"::float              AS insulin_nuechtern,
    "cholesterin_gesamt"::float             AS cholesterin_gesamt,
    "cholesterin_hdl"::float                AS cholesterin_hdl,
    "cholesterin_ldl"::float                AS cholesterin_ldl,
    "triglyceride"::float                   AS triglyceride,

    -- Entzündung
    "crp"::float                            AS crp,
    "crp_hochsensitiv"::float               AS crp_hochsensitiv,

    -- Blutbild
    "leukozyten"::float                     AS leukozyten,
    "lymphozyten_prozent"::float            AS lymphozyten_prozent,
    "monozyten_prozent"::float              AS monozyten_prozent,
    "neutrophile_prozent"::float            AS neutrophile_prozent,
    "eosinophile_prozent"::float            AS eosinophile_prozent,
    "basophile_prozent"::float              AS basophile_prozent,
    "erythrozyten"::float                   AS erythrozyten,
    "haemoglobin"::float                    AS haemoglobin,
    "haematokrit"::float                    AS haematokrit,
    "mcv"::float                            AS mcv,
    "mch"::float                            AS mch,
    "mchc"::float                           AS mchc,
    "rdw"::float                            AS rdw,
    "thrombozyten"::float                   AS thrombozyten,

    -- Vitamine und Eisen
    "vitamin_d"::float                      AS vitamin_d,
    "vitamin_b12"::float                    AS vitamin_b12,
    "folat_serum"::float                    AS folat_serum,
    "ferritin"::float                       AS ferritin,
    "eisen_serum"::float                    AS eisen_serum,

    -- Leber, Niere, Elektrolyte
    "albumin"::float                        AS albumin,
    "gesamtprotein"::float                  AS gesamtprotein,
    "alt_gpt"::float                        AS alt_gpt,
    "ast_got"::float                        AS ast_got,
    "gamma_gt"::float                       AS gamma_gt,
    "alkalische_phosphatase"::float         AS alkalische_phosphatase,
    "bilirubin_gesamt"::float               AS bilirubin_gesamt,
    "kreatinin"::float                      AS kreatinin,
    "harnstoffstickstoff"::float            AS harnstoffstickstoff,
    "harnsaeure"::float                     AS harnsaeure,
    "kalzium"::float                        AS kalzium,
    "natrium"::float                        AS natrium,
    "kalium"::float                         AS kalium,
    "chlorid"::float                        AS chlorid,
    "bicarbonat"::float                     AS bicarbonat,
    "osmolalitaet"::float                   AS osmolalitaet,

    -- Schilddrüse
    "tsh"::float                            AS tsh,
    "t3_frei"::float                        AS t3_frei,
    "t4_frei"::float                        AS t4_frei,
    "t4_gesamt"::float                      AS t4_gesamt,

    -- Herkunft der Zeile
    _source_file        AS quelldatei,
    _loaded_at          AS geladen_am

FROM quelle