{{
    config(
        tags = ['social','portal da transparência', 'benefícios', 'bolsa família'],
        s3_data_dir = bucket() ~ '/augmented/social/portal_transparencia/parquet/',
        post_hook =  ["{{ exporta_portal_transparencia_json(this,'beneficio-geral',\"1=1 \", 'augmented') }}"]
    )
}}

with
main as (
select
    stg.cod_ibge,
    stg.nivel,
    geo.descricao,
    stg.qtd_favorecido,
    round(cast(stg.qtd_favorecido as double) / pop.pop_total, 4) as pop_favorecido_perct,
    stg.valor_parcela,
    stg.valor_medio_parcela,
    stg.qtd_municipios
from {{ ref('stg_portal_transparencia_benefi') }} stg
left join {{ ref('dim_md_geo') }} geo
on stg.cod_ibge = geo.cod_ibge
and stg.nivel = geo.nivel
left join {{ ref('stg_ibge_pop') }} pop
on stg.cod_ibge = pop.cod_ibge
and stg.nivel = pop.nivel
and pop.faixa_etaria = 'Total'
),
ranking_municipal as(
    select
        *,
        dense_rank() over (partition by substring(cod_ibge, 1, 2) order by valor_parcela asc) as ranking_estadual,
        cast(null as bigint) as ranking_nacional
    from main
    where nivel = 'MU'
),
ranking_regional as(
    select
        *,
        cast(null as bigint) as ranking_estadual,
        dense_rank() over (partition by nivel order by valor_parcela asc) as ranking_nacional
    from main
    where nivel = 'REGIAO'
),
ranking_uf as(
    select
        *,
        cast(null as bigint) as ranking_estadual,
        dense_rank() over (partition by nivel order by valor_parcela asc) as ranking_nacional
    from main
    where nivel = 'UF'
),
ranking_br as(
    select
        *,
        cast(null as bigint) as ranking_estadual,
        cast(null as bigint) as ranking_nacional
    from main
    where nivel = 'BR'
),
final as(
    select * from ranking_municipal union all
    select * from ranking_regional union all
    select * from ranking_uf union all
    select * from ranking_br
)
select
    *,
    cast(current_timestamp as timestamp) as refresh_dt
from final

