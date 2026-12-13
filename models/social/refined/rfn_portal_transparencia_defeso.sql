{{
    config(
        materialized='incremental',
        incremental_strategy = 'insert_overwrite',
        tags = ['social','portal da transparência', 'benefícios', 'seguro defeso'],
        s3_data_dir = bucket() ~ '/refined/social/portal_transparencia/parquet/',
        partitioned_by = ['ano','mes']
    )
}}


select
    siafi.cod_ibge ,
    sd.mes_referencia,
    sd.uf,
    sd.codigo_municipio_siafi,
    sd.nome_municipio,
    sd.nis_favorecido,
    sd.rgp_favorecido,
    sd.nome_favorecido,
    sd.valor_parcela,
    cast(current_timestamp as timestamp) as refresh_dt,
    sd.ano,
    sd.mes
from {{ source('social', 'raw_pt_seguro_defeso') }}  sd
left join {{ source('master_data', 'raw_md_siafi_ibge') }} siafi
on lpad(trim(sd.codigo_municipio_siafi), 4, '0') = lpad(trim(siafi.cod_siafi), 4, '0')
order by ano, mes

