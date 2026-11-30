{{ config(
        tags = ['social','portal da transparência', 'benefícios', 'bpc'],
        s3_data_dir = bucket() ~ '/staging/social/portal_transparencia/parquet/'
) }}

with
-- MU
municipio_bpc as (
    select
        cod_ibge,
        'MU' nivel,
        ano,
        'BPC' as beneficio,
        count(distinct nis_beneficiario) as qtd_favorecido ,
        sum(try_cast(replace(trim(valor_parcela), ',', '.') as double)) as  valor_parcela,
        count(distinct cod_ibge) as qtd_municipios
    from {{ ref('rfn_portal_transparencia_bpc') }}
    group by 1,2,3
),

-- BR
brasil_bpc as (
    select
        '76' as cod_ibge,
        'BR' nivel,
        ano,
        'BPC' as beneficio,
        count(distinct nis_beneficiario) as qtd_favorecido ,
        sum(try_cast(replace(trim(valor_parcela), ',', '.') as double)) as  valor_parcela,
        count(distinct cod_ibge) as qtd_municipios
    from {{ ref('rfn_portal_transparencia_bpc') }}
    group by 1,2,3
),

-- UF
uf_bpc as (
    select
        substring(cod_ibge, 1, 2) as cod_ibge,
        'UF' nivel,
        ano,
        'BPC' as beneficio,
        count(distinct nis_beneficiario) as qtd_favorecido ,
        sum(try_cast(replace(trim(valor_parcela), ',', '.') as double)) as  valor_parcela,
        count(distinct cod_ibge) as qtd_municipios
    from {{ ref('rfn_portal_transparencia_bpc') }}
    group by 1,2,3
),

-- REGIÃO
regiao_bpc as (
    select
        substring(cod_ibge, 1, 1) as cod_ibge,
        'REGIAO' nivel,
        ano,
        'Novo Bolsa Família' as beneficio,
        count(distinct nis_beneficiario) as qtd_favorecido ,
        sum(try_cast(replace(trim(valor_parcela), ',', '.') as double)) as  valor_parcela,
        count(distinct cod_ibge) as qtd_municipios
    from {{ ref('rfn_portal_transparencia_bpc') }}
    group by 1,2,3
),


-- Consolidação dos quatro níveis geográficos
final as (
    select * from municipio_bpc
    union all
    select * from brasil_bpc
    union all
    select * from uf_bpc
    union all
    select * from regiao_bpc
)


----
select
    *,
    valor_parcela/qtd_favorecido as valor_medio_parcela,
    cast(current_timestamp as timestamp) as refresh_dt
from final