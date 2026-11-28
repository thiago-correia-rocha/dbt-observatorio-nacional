{{
    config(
        tags=['datasus', 'saúde', 'covid-19','pandemia' ,'vacina'],
        s3_data_dir = bucket() ~ '/refined/saude/datasus/parquet/'
    )
}}

select
    try_cast(nullif(trim(date), '') as date) as date,
    state as uf,
    city as municipio,
    ibgeID as cod_ibge,
    cast(dose as int) as dose,
    vaccine,
    sex,
    age,
    cast(count as int) as  count,
    cast(pop2021 as int) as  pop2021,
    cast(current_timestamp as timestamp) as refresh_dt
from {{ source('saude', 'raw_datasus_covid_vac_mun') }}