{{ config(
        tags = ['eleitoral', 'tse', 'eleicoes', 'eleitos'],
        s3_data_dir = bucket() ~ '/augmented/eleitoral/tse/parquet/',
        post_hook = ["{{ exporta_tse_json(this,'eleitos',\"1=1\",'augmented') }}"]
) }}

with

main as (
    select
        cod_ibge,
        nivel,
        cod_ibge_uf,
        cod_ibge_regiao,
        ano,
        turno,
        cd_tipo_eleicao,
        cd_eleicao,

        cd_cargo,
        ds_cargo,
        sg_ue,

        sq_candidato,
        nr_candidato,
        nm_candidato,
        nm_urna_candidato,

        nr_partido,
        sg_partido,
        nm_partido,
        sg_federacao,

        ds_genero,
        ds_cor_raca,
        ds_grau_instrucao,
        ds_estado_civil,
        ds_ocupacao,

        nr_idade_data_posse,
        faixa_etaria,
        sg_uf_nascimento,

        st_reeleicao,
        ds_sit_tot_turno,
        tipo_eleicao_candidato,

        qtd_votos_validos,
        total_votos_validos,
        votos_validos_perct,
        ranking_votacao_territorio

    from {{ ref('stg_tse_eleitos') }}
)

select
    a.*,
    geo.descricao,
    cast(current_timestamp as timestamp) as refresh_dt
from main a
left join {{ ref('dim_md_geo') }} geo
    on a.cod_ibge = geo.cod_ibge
    and a.nivel = geo.nivel
