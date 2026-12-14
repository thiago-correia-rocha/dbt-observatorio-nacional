{{  config(
    tags = ['ibge','demografia','população','povo originário','indígena'],
    s3_data_dir = bucket() ~ '/refined/demografia/ibge/parquet/'
) }}

with
final as (

    select
        trim(cod_ibge) as cod_ibge,
        trim(faixa_etaria) as faixa_etaria,
        try_cast(total as int) as total,
        try_cast(homens as int) as homens,
        try_cast(mulheres as int) as mulheres

    from {{ source('demografia', 'raw_ibge_pop_ind_genero') }}

    where nullif(trim(cod_ibge), '') is not null
      and nullif(trim(faixa_etaria), '') is not null
      and trim(faixa_etaria) <> 'Total'

)

select
    cod_ibge,
    case
        when faixa_etaria = '100 anos ou mais'
            then '100-mais'
        else regexp_replace(faixa_etaria, '^([0-9]+) a ([0-9]+) anos$','$1-$2')
    end as faixa_etaria,
    total,
    homens,
    mulheres,
    cast(current_timestamp as timestamp) as refresh_dt
from final