{{
    config(
        tags=['ibge', 'demografia', 'habitação','favela'],
        s3_data_dir = bucket() ~ '/refined/demografia/ibge/parquet/',
        post_hook = ["{{ exporta_ibge_json(this,'favela-comunidades',\"1=1\",'refined') }}"]
    )
}}

select
    cod as cod_ibge,
    favela_completa ,
    sigla ,
    favela ,
    municipio ,
    cast(nullif(trim(domicilios),'') as int) as domicilios,
    cast(current_timestamp as timestamp) as refresh_dt
from {{ source('demografia', 'raw_ibge_hab_rel_fav') }}