{{ config(
    tags = ['ibge','demografia','população' ,'linha do tempo'],
    s3_data_dir = bucket() ~ '/staging/demografia/ibge/parquet/'
) }}

with
----------------------------------U     F-----------------------------------------------------------------------
cte_uf as (
select
    cep,
    nivel,
    sigla,
    pop_ano_1872,
    pop_ano_1890,
    pop_ano_1900,
    pop_ano_1920,
    pop_ano_1940,
    pop_ano_1950,
    pop_ano_1960,
    pop_ano_1970,
    pop_ano_1980,
    pop_ano_1991,
    pop_ano_2000,
    pop_ano_2010
from {{ ref('rfn_ibge_pop_hist_uf') }}
),


---UNPIVOT DAS UFs
main_uf as (
    select
        'UF' as nivel,
        uf.sigla as descricao,
        unpivot.ano,
        unpivot.pop_total

    from cte_uf uf
    cross join unnest (
        array [
               '1872',
               '1890',
               '1900',
               '1920',
               '1940',
               '1950',
               '1960',
               '1970',
               '1980',
               '1991',
               '2000',
               '2010'
        ],
        array [
            pop_ano_1872,
            pop_ano_1890,
            pop_ano_1900,
            pop_ano_1920,
            pop_ano_1940,
            pop_ano_1950,
            pop_ano_1960,
            pop_ano_1970,
            pop_ano_1980,
            pop_ano_1991,
            pop_ano_2000,
            pop_ano_2010
        ]
    ) as unpivot (ano,pop_total)

),

----------------------------------M     U   N   I   C   I   P   I   O-------------------------------------------
cte_mun as (
select
    municipio_c_uf,
    uf ,
    municipio ,
    pop_ano_1970,
    pop_ano_1980,
    pop_ano_1991,
    pop_ano_2000,
    pop_ano_2010
from {{ ref('rfn_ibge_pop_hist_mun') }}
),


---UNPIVOT DOS MUNICIPIOS
main_mun as (
    select
        'MU' as nivel,
        mu.municipio  as descricao,
        unpivot.ano,
        unpivot.pop_total

    from cte_mun mu
    cross join unnest (
        array [
               '1970',
               '1980',
               '1991',
               '2000',
               '2010'
        ],
        array [
            pop_ano_1970,
            pop_ano_1980,
            pop_ano_1991,
            pop_ano_2000,
            pop_ano_2010
        ]
    ) as unpivot (ano,pop_total)

),


----------------------------------R     E   G   I   A   O------------------------------------------------------
main_regiao as (
    select
        'REGIAO' as nivel,
        case
            when descricao in ('AC', 'AP', 'AM', 'PA', 'RO', 'RR', 'TO') then 'Norte'
            when descricao in ('AL', 'BA', 'CE', 'MA', 'PB', 'PE', 'PI', 'RN', 'SE') then 'Nordeste'
            when descricao in ('ES', 'MG', 'RJ', 'SP') then 'Sudeste'
            when descricao in ('PR', 'RS', 'SC') then 'Sul'
            when descricao in ('DF', 'GO', 'MT', 'MS') then 'Centro-Oeste'
        end as descricao,
        ano,
        sum(pop_total) as pop_total
    from main_uf
    where descricao in (
        'AC', 'AP', 'AM', 'PA', 'RO', 'RR', 'TO',
        'AL', 'BA', 'CE', 'MA', 'PB', 'PE', 'PI', 'RN', 'SE',
        'ES', 'MG', 'RJ', 'SP',
        'PR', 'RS', 'SC',
        'DF', 'GO', 'MT', 'MS'
    )
    group by 1, 2, 3
),


----------------------------------B     R----------------------------------------------------------------------
main_br as (
    select
        'BR' as nivel,
        'Brasil'descricao,
        ano,
        sum(pop_total) as pop_total
    from main_uf
    group by  3
),

final as (
    select * from main_mun union all
    select * from main_uf union all
    select * from main_regiao union all
    select * from main_br
)

select
    *,
    cast(current_timestamp as timestamp) as refresh_dt
from final
