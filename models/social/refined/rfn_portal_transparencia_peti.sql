{{
    config(
        materialized='incremental',
        incremental_strategy = 'insert_overwrite',
        tags = ['social','portal da transparência', 'benefícios', 'peti'],
        s3_data_dir = bucket() ~ '/refined/social/portal_transparencia/parquet/',
        partitioned_by = ['ano','mes']
    )
}}


select
    siafi.cod_ibge ,
    peti.mes_referencia ,
    peti.uf,
    peti.codigo_siafi_municipio ,
    peti.nome_municipio ,
    peti.nis_favorecido ,
    peti.nome_favorecido ,
    peti.valor_parcela ,
    cast(current_timestamp as timestamp) as refresh_dt,
    peti.ano,
    peti.mes
from {{ source('social', 'raw_pt_peti') }}  peti
left join {{ source('master_data', 'raw_md_siafi_ibge') }} siafi
on lpad(trim(peti.codigo_siafi_municipio), 4, '0') = lpad(trim(siafi.cod_siafi), 4, '0')
order by ano, mes

