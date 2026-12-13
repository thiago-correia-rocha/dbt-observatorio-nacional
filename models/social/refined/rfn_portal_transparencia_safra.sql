{{
    config(
        materialized='incremental',
        incremental_strategy = 'insert_overwrite',
        tags = ['social','portal da transparência', 'benefícios', 'garantia safra'],
        s3_data_dir = bucket() ~ '/refined/social/portal_transparencia/parquet/',
        partitioned_by = ['ano','mes']
    )
}}


select
    siafi.cod_ibge ,
    gs.mes_referencia,
    gs.uf,
    gs.codigo_municipio_siafi,
    gs.nome_municipio,
    gs.nis_favorecido,
    gs.nome_favorecido,
    gs.valor_parcela,
    cast(current_timestamp as timestamp) as refresh_dt,
    gs.ano,
    gs.mes
from {{ source('social', 'raw_pt_garantia_safra') }}  gs
left join {{ source('master_data', 'raw_md_siafi_ibge') }} siafi
on lpad(trim(gs.codigo_municipio_siafi), 4, '0') = lpad(trim(siafi.cod_siafi), 4, '0')
order by ano, mes

