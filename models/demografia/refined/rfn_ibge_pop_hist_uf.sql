{{  config(
    tags = ['ibge','demografia','população'],
    s3_data_dir = bucket() ~ '/refined/demografia/ibge/parquet/'
) }}

select
    cep,
    nivel,
    sigla,
    try_cast(_1872 as int) as pop_ano_1872,
    try_cast(_1890 as int) as pop_ano_1890,
    try_cast(_1900 as int) as pop_ano_1900,
    try_cast(_1920 as int) as pop_ano_1920,
    try_cast(_1940 as int) as pop_ano_1940,
    try_cast(_1950 as int) as pop_ano_1950,
    try_cast(_1960 as int) as pop_ano_1960,
    try_cast(_1970 as int) as pop_ano_1970,
    try_cast(_1980 as int) as pop_ano_1980,
    try_cast(_1991 as int) as pop_ano_1991,
    try_cast(_2000 as int) as pop_ano_2000,
    try_cast(_2010 as int) as pop_ano_2010,
    cast(current_timestamp as timestamp) as refresh_dt

from {{ source('demografia', 'raw_ibge_pop_hist_uf') }}
where nivel = 'UF'