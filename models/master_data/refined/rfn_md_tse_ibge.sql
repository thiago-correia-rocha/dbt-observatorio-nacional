{{
    config(
        tags = ['master_data', 'tse', 'ibge'],
        s3_data_dir = bucket() ~ '/refined/master_data/parquet/'
    )
}}

with

main as (
    select distinct
        trim(cd_uf_tse) as cd_uf_tse,
        nullif(trim(cd_uf_ibge), '') as cod_ibge_uf,
        upper(trim(sg_uf)) as sg_uf,
        trim(nm_uf) as nm_uf,
        trim(cd_municipio_tse) as cd_municipio_tse,
        trim(nm_municipio_tse) as nm_municipio_tse,
        nullif(trim(cd_municipio_ibge), '') as cod_ibge,
        trim(nm_municipio_ibge) as nm_municipio_ibge
    from {{ source('master_data', 'raw_md_tse_ibge') }}
)

select
    *,
    substring(cod_ibge_uf, 1, 1) as cod_ibge_regiao,
    cast(current_timestamp as timestamp) as refresh_dt
from main