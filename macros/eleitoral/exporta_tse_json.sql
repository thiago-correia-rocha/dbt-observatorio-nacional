{% macro exporta_tse_json(table_name, export, filtro, layer) %}

    {% set destino = bucket() ~ '/' ~ layer ~ '/eleitoral/tse/json/' ~ table_name.identifier ~ '/' ~ export ~ '/' %}

    {% set campos = ['cod_ibge', 'nivel', 'descricao', 'ano', 'cd_tipo_eleicao'] %}
    {% if export == 'composicao-partidaria' %}
        {% set campos = campos + [
            'ds_cargo', 'sg_partido', 'qtd_cadeiras', 'total_cadeiras', 'cadeiras_perct',
            'qtd_eleitos_qp', 'qtd_eleitos_media', 'qtd_eleitos_majoritario',
            'ranking_partido', 'eleitos_qp_perct', 'eleitos_media_perct'
        ] %}
    {% elif export in ['eleitos', 'resultados-eleicoes'] %}
        {% set campos = campos + [
            'turno', 'cd_eleicao', 'ds_cargo', 'sg_ue', 'sq_candidato',
            'nr_candidato', 'nm_urna_candidato', 'sg_partido', 'qtd_votos_validos',
            'total_votos_validos', 'votos_validos_perct', 'ranking_votacao_territorio'
        ] %}
        {% if export == 'eleitos' %}
            {% set campos = campos + [
                'sg_federacao', 'ds_genero', 'ds_cor_raca', 'ds_grau_instrucao',
                'ds_estado_civil', 'ds_ocupacao', 'nr_idade_data_posse', 'faixa_etaria',
                'sg_uf_nascimento', 'st_reeleicao', 'tipo_eleicao_candidato'
            ] %}
        {% else %}
            {% set campos = campos + [
                'st_eleito_titular', 'st_mais_votado_territorio', 'st_turno_final'
            ] %}
        {% endif %}
    {% else %}
        {{ exceptions.raise_compiler_error('Exportação TSE desconhecida: ' ~ export) }}
    {% endif %}

    {% if execute %}
        {% do run_query('SELECT 1') %}
        {% do adapter.delete_from_s3(destino) %}
    {% endif %}

    unload (
        select {{ campos | join(', ') }}
        from {{ table_name }}
        where {{ filtro }}
    )
    to '{{ destino }}'
    with (
        format = 'json',
        compression = 'none'
    )

{% endmacro %}
