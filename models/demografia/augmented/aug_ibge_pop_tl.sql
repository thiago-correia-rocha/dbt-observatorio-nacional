{{
    config(
        tags = ['ibge','população','linha do tempo'],
        s3_data_dir = bucket() ~ '/augmented/demografia/ibge/parquet/',
        post_hook =  ["{{ exporta_ibge_json(this,'populacao-tl',\"1=1\",'augmented') }}"]
    )
}}

with
hist as (
    select
        loc.cod_ibge,
        loc.nivel,
        loc.descricao,
        pop.ano,
        pop.pop_total
    from {{ ref('stg_ibge_pop_hist') }} pop

    left join {{ ref('dim_md_geo') }} loc
    on  pop.descricao = loc.descricao
    and pop.nivel = loc.nivel
),

censo as (
    select
        loc.cod_ibge,
        loc.nivel,
        loc.descricao,
        '2022' as ano,
        pop.pop_total
    from {{ ref('stg_ibge_pop_censo') }} pop

    left join {{ ref('dim_md_geo') }} loc
    on  pop.cod_ibge = loc.cod_ibge
    and pop.nivel = loc.nivel
    and pop.faixa_etaria = 'Total'
),

atual as (
    select
        loc.cod_ibge,
        loc.nivel,
        loc.descricao,
        pop.ano,
        pop.pop_total
    from {{ ref('stg_ibge_pop_atual') }} pop

    left join {{ ref('dim_md_geo') }} loc
    on  pop.cod_ibge = loc.cod_ibge
    and pop.nivel = loc.nivel
),

final as (
    select * from hist union all
    select * from censo union all
    select * from atual
)

select
    *,
    cast(current_timestamp as timestamp) as refresh_dt
from final