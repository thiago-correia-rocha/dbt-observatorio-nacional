{{  config(
    tags = ['ibge','demografia','população'],
    s3_data_dir = bucket() ~ '/refined/demografia/ibge/parquet/'
) }}

select
    municipio_c_uf,
    uf ,
    municipio ,
    try_cast("1970" as int) pop_ano_1970 ,
    try_cast("1980" as int) pop_ano_1980 ,
    try_cast("1991" as int) pop_ano_1991 ,
    try_cast("2000" as int) pop_ano_2000 ,
    try_cast("2010" as int) pop_ano_2010 ,
    cast(current_timestamp as timestamp) as refresh_dt

from {{ source('demografia', 'raw_ibge_pop_hist_mun') }}