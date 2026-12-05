{{  config(
    tags = ['ibge','demografia','população' ,'linha do tempo'],
    s3_data_dir = bucket() ~ '/staging/demografia/ibge/parquet/'
) }}


with
main as (
    select
        concat(cod_uf,cod_mun) as cod_ibge,
        ano,
        pop_total as pop_total
    from {{ ref('rfn_ibge_pop_atual') }}
),
regiao as (
    select
        substring(cod_ibge,1,1) as cod_ibge,
        'REGIAO' as nivel,
        ano,
        sum(try_cast(pop_total as int)) as pop_total
    from main
    group by 1,2,3
),
uf as (
    select
        substring(cod_ibge,1,2) as cod_ibge,
        'UF' as nivel,
        ano,
        sum(try_cast(pop_total as int)) as pop_total
    from main
    group by 1,2,3
),
mun as (
    select
        cod_ibge,
        'MU' as nivel,
        ano,
        try_cast(pop_total as int)
    from main
),
br as (
    select
        '76' as cod_ibge,
        'BR' as nivel,
        ano,
        sum(try_cast(pop_total as int)) as pop_total
    from main
    group by 3
),
final as (
    select * from regiao union all
    select * from uf union all
    select * from mun union all
    select * from br
)
select
    *,
    cast(current_timestamp as timestamp) as refresh_dt
from final