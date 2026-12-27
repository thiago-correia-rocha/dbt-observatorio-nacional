{% macro tse_raw() %}
    {% do recria_tse_raw(bucket()) %}
{% endmacro %}

{% macro recria_tse_raw(bucket_origem) %}
    {% call statement() %}
        create database if not exists eleitoral;
    {% endcall %}

    {% call statement('drop_raw_tse_resultados_eleicoes') %}
        drop table if exists eleitoral.raw_tse_resultados_eleicoes;
    {% endcall %}

    {% call statement() %}
        create external table if not exists eleitoral.raw_tse_resultados_eleicoes (
            dt_geracao string,
            hh_geracao string,
            ano_eleicao string,
            cd_tipo_eleicao string,
            nm_tipo_eleicao string,
            nr_turno string,
            cd_eleicao string,
            ds_eleicao string,
            dt_eleicao string,
            tp_abrangencia string,
            sg_uf string,
            sg_ue string,
            nm_ue string,
            cd_municipio string,
            nm_municipio string,
            nr_zona string,
            cd_cargo string,
            ds_cargo string,
            sq_candidato string,
            nr_candidato string,
            nm_candidato string,
            nm_urna_candidato string,
            nm_social_candidato string,
            cd_situacao_candidatura string,
            ds_situacao_candidatura string,
            cd_detalhe_situacao_cand string,
            ds_detalhe_situacao_cand string,
            cd_situacao_julgamento string,
            ds_situacao_julgamento string,
            cd_situacao_cassacao string,
            ds_situacao_cassacao string,
            cd_situacao_dconst_diploma string,
            ds_situacao_dconst_diploma string,
            tp_agremiacao string,
            nr_partido string,
            sg_partido string,
            nm_partido string,
            nr_federacao string,
            nm_federacao string,
            sg_federacao string,
            ds_composicao_federacao string,
            sq_coligacao string,
            nm_coligacao string,
            ds_composicao_coligacao string,
            st_voto_em_transito string,
            qt_votos_nominais string,
            nm_tipo_destinacao_votos string,
            qt_votos_nominais_validos string,
            cd_sit_tot_turno string,
            ds_sit_tot_turno string
        )
        partitioned by (
            ano string,
            turno string
        )
        stored as parquet
        location '{{ bucket_origem }}/raw/eleitoral/tse/parquet/resultados_eleicoes/'
    {% endcall %}

    {% call statement() %}
        msck repair table eleitoral.raw_tse_resultados_eleicoes;
    {% endcall %}

    {% call statement('drop_raw_tse_perfil_candidato') %}
        drop table if exists eleitoral.raw_tse_perfil_candidato;
    {% endcall %}

    {% call statement() %}
        create external table if not exists eleitoral.raw_tse_perfil_candidato (
            dt_geracao string,
            hh_geracao string,
            ano_eleicao string,
            cd_tipo_eleicao string,
            nm_tipo_eleicao string,
            nr_turno string,
            cd_eleicao string,
            ds_eleicao string,
            dt_eleicao string,
            tp_abrangencia string,
            sg_uf string,
            sg_ue string,
            nm_ue string,
            cd_cargo string,
            ds_cargo string,
            sq_candidato string,
            nr_candidato string,
            nm_candidato string,
            nm_urna_candidato string,
            nm_social_candidato string,
            nr_cpf_candidato string,
            ds_email string,
            cd_situacao_candidatura string,
            ds_situacao_candidatura string,
            tp_agremiacao string,
            nr_partido string,
            sg_partido string,
            nm_partido string,
            nr_federacao string,
            nm_federacao string,
            sg_federacao string,
            ds_composicao_federacao string,
            sq_coligacao string,
            nm_coligacao string,
            ds_composicao_coligacao string,
            sg_uf_nascimento string,
            dt_nascimento string,
            nr_idade_data_posse string,
            nr_titulo_eleitoral_candidato string,
            cd_genero string,
            ds_genero string,
            cd_grau_instrucao string,
            ds_grau_instrucao string,
            cd_estado_civil string,
            ds_estado_civil string,
            cd_cor_raca string,
            ds_cor_raca string,
            cd_ocupacao string,
            ds_ocupacao string,
            cd_sit_tot_turno string,
            ds_sit_tot_turno string,
            st_reeleicao string,
            st_declarar_bens string,
            vr_despesa_max_campanha string,
            st_prest_contas string
        )
        partitioned by (
            ano string,
            turno string
        )
        stored as parquet
        location '{{ bucket_origem }}/raw/eleitoral/tse/parquet/perfil_candidatos/'
    {% endcall %}

    {% call statement() %}
        msck repair table eleitoral.raw_tse_perfil_candidato;
    {% endcall %}

{% endmacro %}
