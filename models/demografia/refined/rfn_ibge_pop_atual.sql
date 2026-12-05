{{  config(
    tags = ['ibge','demografia','população'],
    s3_data_dir = bucket() ~ '/refined/demografia/ibge/parquet/'
) }}

select
    concat("cod. uf","cod. munic") as cod_ibge,
    uf ,
    "cod. uf" ,
    "cod. munic" ,
    "nome do município" ,
    "população estimada",
    ano,
    cast(current_timestamp as timestamp) as refresh_dt

from {{ source('demografia', 'raw_ibge_pop_atual') }}