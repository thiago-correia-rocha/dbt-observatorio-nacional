{{
    config(
        tags=['datasus', 'saúde', 'covid-19', 'pandemia', 'caso e óbito'],
        s3_data_dir = bucket() ~ '/augmented/saude/datasus/parquet/',
        post_hook =  ["{{ exporta_datasus_json(this,'covid-caso',\"1=1 \", 'augmented') }}"]
    )
}}

with
caso as (
    select
        cod_ibge,
        nivel,
        covid_obit,
        covid_caso,
        covid_obit_100_mil,
        covid_caso_100_mil,
        covid_obit_por_caso,
        covid_data,
        covid_novo_caso,
        covid_novo_obit,
        ultima_data
    from {{ ref('stg_datasus_covid_caso') }} caso
),

main as (
select
    caso.cod_ibge,
    caso.nivel,
    geo.descricao,
    caso.covid_obit,
    round(cast(caso.covid_obit as double) / pop.pop_total, 4) as obit_perct,
    caso.covid_caso,
    round(cast(caso.covid_caso as double) / pop.pop_total, 4) as caso_perct,
    caso.covid_obit_100_mil,
    caso.covid_caso_100_mil,
    caso.covid_obit_por_caso,
    caso.covid_data,
    caso.covid_novo_caso,
    caso.covid_novo_obit,
    caso.ultima_data
from caso
left join {{ ref('stg_ibge_pop_censo') }} pop
on caso.cod_ibge = pop.cod_ibge
and pop.faixa_etaria = 'Total'
left join {{ ref('dim_md_geo') }} geo
on caso.cod_ibge = geo.cod_ibge
and caso.nivel = geo.nivel
),
ranking_municipal as(
    select
        *,
        dense_rank() over (partition by substring(cod_ibge, 1, 2) order by caso_perct asc) as ranking_estadual,
        cast(null as bigint) as ranking_nacional
    from main
    where nivel = 'MU'
),
ranking_regional as(
    select
        *,
        cast(null as bigint) as ranking_estadual,
        dense_rank() over (partition by nivel order by caso_perct asc) as ranking_nacional
    from main
    where nivel = 'REGIAO'
),
ranking_uf as(
    select
        *,
        cast(null as bigint) as ranking_estadual,
        dense_rank() over (partition by nivel order by caso_perct asc) as ranking_nacional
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

