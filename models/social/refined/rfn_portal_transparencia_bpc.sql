{{
    config(
        materialized='incremental',
        incremental_strategy = 'insert_overwrite',
        tags = ['social','portal da transparência', 'benefícios', 'bpc'],
        s3_data_dir = bucket() ~ '/refined/social/portal_transparencia/parquet/',
        partitioned_by = ['ano','mes']
    )
}}


select
    siafi.cod_ibge ,
    bpc.mes_competencia ,
    bpc.mes_referencia ,
    bpc.uf,
    bpc.codigo_municipio_siafi ,
    bpc.nome_municipio ,
    bpc.cpf_beneficiario ,
    bpc.nis_beneficiario ,
    bpc.nome_beneficiario ,
    bpc.valor_parcela ,
    cast(current_timestamp as timestamp) as refresh_dt,
    bpc.ano,
    bpc.mes
from {{ source('social', 'raw_pt_bpc') }}  bpc
left join {{ source('master_data', 'raw_md_siafi_ibge') }} siafi
on lpad(trim(bpc.codigo_municipio_siafi), 4, '0') = lpad(trim(siafi.cod_siafi), 4, '0')
order by ano, mes

