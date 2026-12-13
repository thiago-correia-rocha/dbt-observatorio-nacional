{{
    config(
        materialized='incremental',
        incremental_strategy='insert_overwrite',
        tags=['social', 'portal da transparência', 'benefícios', 'auxílio reconstrução'],
        s3_data_dir=bucket() ~ '/refined/social/portal_transparencia/parquet/',
        partitioned_by=['ano', 'mes']
    )
}}

select
    siafi.cod_ibge,
    ar.data_efetivacao_parcela,
    ar.uf,
    ar.nome_municipio,
    ar.cpf_favorecido,
    ar.nome_favorecido,
    ar.valor_parcela,
    cast(current_timestamp as timestamp) as refresh_dt,
    ar.ano,
    ar.mes
from {{ source('social', 'raw_pt_auxilio_reconstrucao') }} ar
left join {{ source('master_data', 'raw_md_siafi_ibge') }} siafi
on upper(trim(ar.uf)) = upper(trim(siafi.uf)) -- Ajuste o nome da coluna de UF da siafi se necessário
and lower(trim(regexp_replace(ar.nome_municipio, '[^a-zA-Z0-9 ]', ''))) = lower(trim(regexp_replace(siafi.municipio, '[^a-zA-Z0-9 ]', '')))

