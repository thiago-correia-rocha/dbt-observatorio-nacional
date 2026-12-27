{% macro exporta_tse_json(table_name, export, filtro, layer) %}

    {% set destino = bucket() ~ '/' ~ layer ~ '/eleitoral/tse/json/' ~ table_name.identifier ~ '/' ~ export ~ '/' %}

    {% if execute %}
        {% do run_query('SELECT 1') %}
        {% do adapter.delete_from_s3(destino) %}
    {% endif %}

    unload (
        select *
        from {{ table_name }}
        where {{ filtro }}
    )
    to '{{ destino }}'
    with (
        format = 'json',
        compression = 'none'
    )

{% endmacro %}
