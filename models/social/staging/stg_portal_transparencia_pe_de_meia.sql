{{ config(
        tags = ['social','portal da transparência', 'benefícios', 'pé de meia'],
        s3_data_dir = bucket() ~ '/staging/social/portal_transparencia/parquet/'
) }}

with
-- MU
municipio_pe as (
    select
        cod_ibge,
        'MU' nivel,
        ano,
        'Pé de Meia' as beneficio,
        --Contagem de beneficiario. Quando o beneficiario é menor de idade, contar o responsável
        count(distinct coalesce(nullif(trim(nis_beneficiario), ''),nullif(trim(nis_responsavel), ''))) as qtd_favorecido,
        sum(try_cast(replace(trim(valor_parcela), ',', '.') as double)) as  valor_parcela,
        count(distinct cod_ibge) as qtd_municipios
    from {{ ref('rfn_portal_transparencia_pe_de_meia') }}
    group by 1,2,3,4
),

-- BR
brasil_pe as (
    select
        '76' as cod_ibge,
        'BR' nivel,
        ano,
        'Pé de Meia' as beneficio,
        count(distinct coalesce(nullif(trim(nis_beneficiario), ''),nullif(trim(nis_responsavel), ''))) as qtd_favorecido,
        sum(try_cast(replace(trim(valor_parcela), ',', '.') as double)) as  valor_parcela,
        count(distinct cod_ibge) as qtd_municipios
    from {{ ref('rfn_portal_transparencia_pe_de_meia') }}
    group by 1,2,3,4
),

-- UF
uf_pe as (
    select
        substring(cod_ibge, 1, 2) as cod_ibge,
        'UF' nivel,
        ano,
        'Pé de Meia' as beneficio,
        count(distinct coalesce(nullif(trim(nis_beneficiario), ''),nullif(trim(nis_responsavel), ''))) as qtd_favorecido,
        sum(try_cast(replace(trim(valor_parcela), ',', '.') as double)) as  valor_parcela,
        count(distinct cod_ibge) as qtd_municipios
    from {{ ref('rfn_portal_transparencia_pe_de_meia') }}
    group by 1,2,3,4
),

-- REGIÃO
regiao_pe as (
    select
        substring(cod_ibge, 1, 1) as cod_ibge,
        'REGIAO' nivel,
        ano,
        'Pé de Meia' as beneficio,
        count(distinct coalesce(nullif(trim(nis_beneficiario), ''),nullif(trim(nis_responsavel), ''))) as qtd_favorecido,
        sum(try_cast(replace(trim(valor_parcela), ',', '.') as double)) as  valor_parcela,
        count(distinct cod_ibge) as qtd_municipios
    from {{ ref('rfn_portal_transparencia_pe_de_meia') }}
    group by 1,2,3,4
),


-- Consolidação dos quatro níveis geográficos
final as (
    select * from municipio_pe
    union all
    select * from brasil_pe
    union all
    select * from uf_pe
    union all
    select * from regiao_pe
)


----
select
    *,
    valor_parcela/qtd_favorecido as valor_medio_parcela,
    cast(current_timestamp as timestamp) as refresh_dt
from final