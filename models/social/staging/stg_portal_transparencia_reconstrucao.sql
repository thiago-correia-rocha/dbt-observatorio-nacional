{{ config(
        tags = ['social','portal da transparência', 'benefícios', 'auxílio reconstrução'],
        s3_data_dir = bucket() ~ '/staging/social/portal_transparencia/parquet/'
) }}

with

main as (
    select
        cod_ibge,
        cast(
            year(
                try(
                    date_parse(
                        trim(data_efetivacao_parcela), '%d/%m/%Y'
                    )
                )
            ) as varchar
        ) as ano,
        valor_parcela
    from {{ ref('rfn_portal_transparencia_reconstrucao') }}
),

-- MU
municipio_reconstrucao as (
    select
        cod_ibge,
        'MU' nivel,
        ano,
        'Auxilio Reconstrucao' as beneficio,
        count(*) as qtd_favorecido,
        sum(try_cast(replace(trim(valor_parcela), ',', '.') as double)) as valor_parcela,
        count(distinct cod_ibge) as qtd_municipios
    from main
    group by 1,2,3
),

-- BR
brasil_reconstrucao as (
    select
        '76' as cod_ibge,
        'BR' nivel,
        ano,
        'Auxilio Reconstrucao' as beneficio,
        count(*) as qtd_favorecido,
        sum(try_cast(replace(trim(valor_parcela), ',', '.') as double)) as valor_parcela,
        count(distinct cod_ibge) as qtd_municipios
    from main
    group by 1,2,3
),

-- UF
uf_reconstrucao as (
    select
        substring(cod_ibge, 1, 2) as cod_ibge,
        'UF' nivel,
        ano,
        'Auxilio Reconstrucao' as beneficio,
        count(*) as qtd_favorecido,
        sum(try_cast(replace(trim(valor_parcela), ',', '.') as double)) as valor_parcela,
        count(distinct cod_ibge) as qtd_municipios
    from main
    group by 1,2,3
),

-- REGIÃO
regiao_reconstrucao as (
    select
        substring(cod_ibge, 1, 1) as cod_ibge,
        'REGIAO' nivel,
        ano,
        'Auxilio Reconstrucao' as beneficio,
        count(*) as qtd_favorecido,
        sum(try_cast(replace(trim(valor_parcela), ',', '.') as double)) as valor_parcela,
        count(distinct cod_ibge) as qtd_municipios
    from main
    group by 1,2,3
),

-- Consolidação dos quatro níveis geográficos
final as (
    select * from municipio_reconstrucao
    union all
    select * from brasil_reconstrucao
    union all
    select * from uf_reconstrucao
    union all
    select * from regiao_reconstrucao
)

----
select
    *,
    valor_parcela/qtd_favorecido as valor_medio_parcela,
    cast(current_timestamp as timestamp) as refresh_dt
from final
where ano is not null