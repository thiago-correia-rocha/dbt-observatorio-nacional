{{ config(
        tags = ['social','portal da transparência', 'benefícios', 'gás do povo'],
        s3_data_dir = bucket() ~ '/staging/social/portal_transparencia/parquet/'
) }}

with

main as (
    select
        *,
        concat(
            nullif(trim(cpf_beneficiario), ''),
            '|',
            nullif(
                upper(
                    regexp_replace(
                        trim(nome_favorecido), '\s+', ' '
                    )
                ),
                ''
            )
        ) as id_favorecido
    from {{ ref('rfn_portal_transparencia_gas_povo') }}
),

-- MU
municipio_gas_povo as (
    select
        cod_ibge,
        'MU' nivel,
        ano,
        'Gas do Povo' as beneficio,
        count(distinct id_favorecido) as qtd_favorecido ,
        sum(try_cast(replace(trim(valor_beneficio), ',', '.') as double)) as  valor_parcela,
        count(distinct cod_ibge) as qtd_municipios
    from main
    group by 1,2,3
),

-- BR
brasil_gas_povo as (
    select
        '76' as cod_ibge,
        'BR' nivel,
        ano,
        'Gas do Povo' as beneficio,
        count(distinct id_favorecido) as qtd_favorecido ,
        sum(try_cast(replace(trim(valor_beneficio), ',', '.') as double)) as  valor_parcela,
        count(distinct cod_ibge) as qtd_municipios
    from main
    group by 1,2,3
),

-- UF
uf_gas_povo as (
    select
        substring(cod_ibge, 1, 2) as cod_ibge,
        'UF' nivel,
        ano,
        'Gas do Povo' as beneficio,
        count(distinct id_favorecido) as qtd_favorecido ,
        sum(try_cast(replace(trim(valor_beneficio), ',', '.') as double)) as  valor_parcela,
        count(distinct cod_ibge) as qtd_municipios
    from main
    group by 1,2,3
),

-- REGIÃO
regiao_gas_povo as (
    select
        substring(cod_ibge, 1, 1) as cod_ibge,
        'REGIAO' nivel,
        ano,
        'Gas do Povo' as beneficio,
        count(distinct id_favorecido) as qtd_favorecido ,
        sum(try_cast(replace(trim(valor_beneficio), ',', '.') as double)) as  valor_parcela,
        count(distinct cod_ibge) as qtd_municipios
    from main
    group by 1,2,3
),


-- Consolidação dos quatro níveis geográficos
final as (
    select * from municipio_gas_povo
    union all
    select * from brasil_gas_povo
    union all
    select * from uf_gas_povo
    union all
    select * from regiao_gas_povo
)


----
select
    *,
    valor_parcela/qtd_favorecido as valor_medio_parcela,
    cast(current_timestamp as timestamp) as refresh_dt
from final