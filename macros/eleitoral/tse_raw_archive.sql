{% macro tse_raw_archive() %}
    {% do recria_tse_raw('s3://observatorio-nacional-archive-fs') %}
{% endmacro %}
