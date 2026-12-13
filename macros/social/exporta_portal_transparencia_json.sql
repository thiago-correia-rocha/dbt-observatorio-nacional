{% macro exporta_portal_transparencia_json(table_name, export, filtro, layer) %}

    {% set bucket ='s3://observatorio-nacional-fs/' ~ layer  ~'/social/portal_transparencia/json/' ~ table_name.identifier ~ '/' ~ export ~ '/'  %}

    {% if export == 'beneficio-novo-bolsa' %}
       {% set  campos = ['cod_ibge','nivel','descricao','ano','beneficio','qtd_favorecido','comparativo_beneficiario','comparativo_valor','pop_favorecido_perct','valor_parcela','qtd_municipios','valor_medio_parcela','ranking_estadual','ranking_nacional'] %}
    {% endif %}

    {% if export == 'beneficio-bpc' %}
       {% set  campos = ['cod_ibge','nivel','descricao','ano','beneficio','qtd_favorecido','comparativo_beneficiario','comparativo_valor','pop_favorecido_perct','valor_parcela','qtd_municipios','valor_medio_parcela','ranking_estadual','ranking_nacional'] %}
    {% endif %}

    {% if export == 'beneficio-peti' %}
       {% set  campos = ['cod_ibge','nivel','descricao','ano','beneficio','qtd_favorecido','comparativo_beneficiario','comparativo_valor','pop_favorecido_perct','valor_parcela','qtd_municipios','valor_medio_parcela','ranking_estadual','ranking_nacional'] %}
    {% endif %}

    {% if export == 'beneficio-pe-de-meia' %}
       {% set  campos = ['cod_ibge','nivel','descricao','ano','beneficio','qtd_favorecido','comparativo_beneficiario','comparativo_valor','pop_favorecido_perct','valor_parcela','qtd_municipios','valor_medio_parcela','ranking_estadual','ranking_nacional'] %}
    {% endif %}

    {% if export == 'beneficio-ab' %}
       {% set  campos = ['cod_ibge','nivel','descricao','ano','beneficio','qtd_favorecido','comparativo_beneficiario','comparativo_valor','pop_favorecido_perct','valor_parcela','qtd_municipios','valor_medio_parcela','ranking_estadual','ranking_nacional'] %}
    {% endif %}

    {% if export == 'beneficio-gas' %}
       {% set  campos = ['cod_ibge','nivel','descricao','ano','beneficio','qtd_favorecido','comparativo_beneficiario','comparativo_valor','pop_favorecido_perct','valor_parcela','qtd_municipios','valor_medio_parcela','ranking_estadual','ranking_nacional'] %}
    {% endif %}

    {% if export == 'beneficio-safra' %}
       {% set  campos = ['cod_ibge','nivel','descricao','ano','beneficio','qtd_favorecido','comparativo_beneficiario','comparativo_valor','pop_favorecido_perct','valor_parcela','qtd_municipios','valor_medio_parcela','ranking_estadual','ranking_nacional'] %}
    {% endif %}

    {% if export == 'beneficio-defeso' %}
       {% set  campos = ['cod_ibge','nivel','descricao','ano','beneficio','qtd_favorecido','comparativo_beneficiario','comparativo_valor','pop_favorecido_perct','valor_parcela','qtd_municipios','valor_medio_parcela','ranking_estadual','ranking_nacional'] %}
    {% endif %}

    {% if export == 'beneficio-emergencial' %}
       {% set  campos = ['cod_ibge','nivel','descricao','ano','beneficio','qtd_favorecido','comparativo_beneficiario','comparativo_valor','pop_favorecido_perct','valor_parcela','qtd_municipios','valor_medio_parcela','ranking_estadual','ranking_nacional'] %}
    {% endif %}

    {% if export == 'beneficio-reconstrucao' %}
       {% set  campos = ['cod_ibge','nivel','descricao','ano','beneficio','qtd_favorecido','comparativo_beneficiario','comparativo_valor','pop_favorecido_perct','valor_parcela','qtd_municipios','valor_medio_parcela','ranking_estadual','ranking_nacional'] %}
    {% endif %}

    {% if execute %}

        {% do run_query('SELECT 1') %}

        {% do adapter.delete_from_s3(bucket) %}

    {% endif %}


	unload (
        select
            {{ campos | join(',\n                ') }}
        from {{ table_name }}
        where {{ filtro }}
    )
    to '{{ bucket }}'
    with (
        format = 'json',
        compression = 'none'
    )

{% endmacro %}