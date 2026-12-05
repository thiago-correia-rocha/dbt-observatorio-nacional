{{  config(
    tags = ['ibge','demografia','população','linha do tempo'],
    s3_data_dir = bucket() ~ '/refined/demografia/ibge/parquet/'
) }}

select
    uf ,
    "cod. uf" as cod_uf,
    "cod. munic" as cod_mun,
    "nome do município" as desc_mun,
    "população estimada" as pop_total,
    ano,
    cast(current_timestamp as timestamp) as refresh_dt

from {{ source('demografia', 'raw_ibge_pop_atual') }}
where "população estimada" is not null