{{  config(
    tags = ['ibge','demografia','população','povo originário','guilombola'],
    s3_data_dir = bucket() ~ '/refined/demografia/ibge/parquet/'
) }}

with
base as (

    select
        cod_ibge,
        trim(uf) as uf,
        trim(municipio) as municipio,
        trim(faixa_etaria) as faixa_etaria,
        try_cast(total as int) as total,
        try_cast(homens as int) as homens,
        try_cast(mulheres as int) as mulheres,
        try_cast(total_em_terras as int) as total_em_terras,
        try_cast(homens_em_terras as int) as homens_em_terras,
        try_cast(mulheres_em_terras as int) as mulheres_em_terras,
        try_cast(total_fora_terras as int) as total_fora_terras,
        try_cast(homens_fora_terras as int) as homens_fora_terras,
        try_cast(mulheres_fora_terras as int) as mulheres_fora_terras

    from {{ source('demografia', 'raw_ibge_pop_quilo_genero') }}

    where nullif(trim(uf), '') is not null
      and nullif(trim(municipio), '') is not null
      and nullif(trim(faixa_etaria), '') is not null
      and trim(faixa_etaria) <> 'Total'

)

select
    b.cod_ibge,
    b.uf,
    b.municipio,
    case
        when b.faixa_etaria = '100 anos ou mais'
            then '100-mais'
        else regexp_replace(b.faixa_etaria,'^([0-9]+) a ([0-9]+) anos$','$1-$2')
    end as faixa_etaria,
    b.total,
    b.homens,
    b.mulheres,
    b.total_em_terras,
    b.homens_em_terras,
    b.mulheres_em_terras,
    b.total_fora_terras,
    b.homens_fora_terras,
    b.mulheres_fora_terras,
    cast(current_timestamp as timestamp) as refresh_dt

    from base b
