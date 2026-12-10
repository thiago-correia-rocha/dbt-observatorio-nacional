{{ config(
        tags = ['social','portal da transparência', 'benefícios', 'auxílio brasil'],
        s3_data_dir = bucket() ~ '/staging/social/portal_transparencia/parquet/'
) }}

with
-- MU
municipio_peti as (
    select
        cod_ibge,
        'MU' nivel,
        ano,
        'Auxilio Brasil' as beneficio,
        count(distinct nis_favorecido) as qtd_favorecido ,
        sum(try_cast(replace(trim(valor_parcela), ',', '.') as double)) as  valor_parcela,
        count(distinct cod_ibge) as qtd_municipios
    from {{ ref('rfn_portal_transparencia_auxilio_brasil') }}
    group by 1,2,3
),

-- BR
brasil_peti as (
    select
        '76' as cod_ibge,
        'BR' nivel,
        ano,
        'Auxilio Brasil' as beneficio,
        count(distinct nis_favorecido) as qtd_favorecido ,
        sum(try_cast(replace(trim(valor_parcela), ',', '.') as double)) as  valor_parcela,
        count(distinct cod_ibge) as qtd_municipios
    from {{ ref('rfn_portal_transparencia_auxilio_brasil') }}
    group by 1,2,3
),

-- UF
uf_peti as (
    select
        substring(cod_ibge, 1, 2) as cod_ibge,
        'UF' nivel,
        ano,
        'Auxilio Brasil' as beneficio,
        count(distinct nis_favorecido) as qtd_favorecido ,
        sum(try_cast(replace(trim(valor_parcela), ',', '.') as double)) as  valor_parcela,
        count(distinct cod_ibge) as qtd_municipios
    from {{ ref('rfn_portal_transparencia_auxilio_brasil') }}
    group by 1,2,3
),

-- REGIÃO
regiao_peti as (
    select
        substring(cod_ibge, 1, 1) as cod_ibge,
        'REGIAO' nivel,
        ano,
        'Auxilio Brasil' as beneficio,
        count(distinct nis_favorecido) as qtd_favorecido ,
        sum(try_cast(replace(trim(valor_parcela), ',', '.') as double)) as  valor_parcela,
        count(distinct cod_ibge) as qtd_municipios
    from {{ ref('rfn_portal_transparencia_auxilio_brasil') }}
    group by 1,2,3
),


-- Consolidação dos quatro níveis geográficos
final as (
    select * from municipio_peti
    union all
    select * from brasil_peti
    union all
    select * from uf_peti
    union all
    select * from regiao_peti
)


----
select
    *,
    valor_parcela/qtd_favorecido as valor_medio_parcela,
    cast(current_timestamp as timestamp) as refresh_dt
from final