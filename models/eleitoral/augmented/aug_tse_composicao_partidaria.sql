{{ config(
        tags = ['eleitoral', 'tse', 'eleicoes', 'composicao partidaria'],
        s3_data_dir = bucket() ~ '/augmented/eleitoral/tse/parquet/',
        post_hook = ["{{ exporta_tse_json(this,'composicao-partidaria',\"1=1\",'augmented') }}"]
) }}

with

main as (
    select
        cod_ibge,
        nivel,
        ano,
        cd_tipo_eleicao,
        cd_cargo,
        ds_cargo,

        nr_partido,
        sg_partido,
        nm_partido,

        qtd_cadeiras,
        total_cadeiras,
        cadeiras_perct,

        qtd_eleitos_qp,
        qtd_eleitos_media,
        qtd_eleitos_majoritario,

        ranking_partido

    from {{ ref('stg_tse_composicao_partidaria') }}
),

indicadores as (
    select
        *,

        round(
            cast(qtd_eleitos_qp as double) / nullif(qtd_cadeiras, 0),6) as eleitos_qp_perct,

        round(
            cast(qtd_eleitos_media as double) / nullif(qtd_cadeiras, 0),
            6) as eleitos_media_perct

    from main
)

select
    a.*,
    geo.descricao,
    cast(current_timestamp as timestamp) as refresh_dt
from indicadores a
left join {{ ref('dim_md_geo') }} geo
    on a.cod_ibge = geo.cod_ibge
    and a.nivel = geo.nivel
