-- =============================================================================
-- Makro html_decode
-- Wandelt HTML-Zeichen aus den NHANES-Dokumentationsseiten in normale Zeichen um.
-- &amp; wird zuletzt ersetzt, um Fehlcodierungen zu vermeiden.
-- =============================================================================
{% macro html_decode(spalte) %}
    TRIM(
        REPLACE(REPLACE(REPLACE(REPLACE(REPLACE(REPLACE(REPLACE(REPLACE(
            {{ spalte }},
            '&nbsp;', ' '),
            '&lt;', '<'),
            '&gt;', '>'),
            '&#39;', ''''),
            '&eacute;', 'é'),
            '&egrave;', 'è'),
            '&ouml;', 'ö'),
            '&amp;', '&')
    )
{% endmacro %}