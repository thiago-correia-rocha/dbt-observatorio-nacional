{{
    config(
        tags=['datasus', 'saúde', 'covid-19', 'pandemia', 'vacinação'],
        s3_data_dir = bucket() ~ '/augmented/saude/datasus/parquet/',
        post_hook =  ["{{ exporta_datasus_json(this,'covid-vac',\"1=1 \", 'augmented') }}"]
    )
}}

with
main as (
select
    vac.cod_ibge,
    vac.nivel,
    geo.descricao,
    vac.vacina,
    vac.genero,
    vac.faixa_etaria,
    vac.vacinado,
    vac.recuperado,
    vac.suspeito,
    vac.teste
from {{ ref('stg_datasus_covid_vac') }} vac
left join {{ ref('dim_md_geo') }} geo
on vac.cod_ibge = geo.cod_ibge
and vac.nivel = geo.nivel
),
ranking_municipal as(
    select
        *,
        dense_rank() over (partition by substring(cod_ibge, 1, 2) order by vacinado asc) as ranking_estadual,
        cast(null as bigint) as ranking_nacional
    from main
    where nivel = 'MU'  and faixa_etaria = 'Total'
),
ranking_regional as(
    select
        *,
        cast(null as bigint) as ranking_estadual,
        dense_rank() over (partition by nivel order by vacinado asc) as ranking_nacional
    from main
    where nivel = 'REGIAO'  and faixa_etaria = 'Total'
),
ranking_uf as(
    select
        *,
        cast(null as bigint) as ranking_estadual,
        dense_rank() over (partition by nivel order by vacinado asc) as ranking_nacional
    from main
    where nivel = 'UF' and faixa_etaria = 'Total'
),
ranking_br as(
    select
        *,
        cast(null as bigint) as ranking_estadual,
        cast(null as bigint) as ranking_nacional
    from main
    where nivel = 'BR'  and faixa_etaria = 'Total'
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

