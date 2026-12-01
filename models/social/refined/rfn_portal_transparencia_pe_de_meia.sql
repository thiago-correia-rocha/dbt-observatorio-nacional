{{
    config(
        materialized='incremental',
        incremental_strategy = 'insert_overwrite',
        tags = ['social','portal da transparência', 'benefícios', 'pé de meia'],
        s3_data_dir = bucket() ~ '/refined/social/portal_transparencia/parquet/',
        partitioned_by = ['ano','mes']
    )
}}


select
    siafi.cod_ibge ,
    pe.mes_referencia ,
    pe.uf,
    pe.codigo_municipio_siafi ,
    pe.nome_municipio ,
    pe.etapa_ensino,
    pe.nis_beneficiario ,
    pe.nis_responsavel ,
    pe.nome_beneficiario ,
    pe.valor_parcela ,
    cast(current_timestamp as timestamp) as refresh_dt,
    pe.ano,
    pe.mes
from {{ source('social', 'raw_pt_pe_de_meia') }}  pe
left join {{ source('master_data', 'raw_md_siafi_ibge') }} siafi
on lpad(trim(pe.codigo_municipio_siafi), 4, '0') = lpad(trim(siafi.cod_siafi), 4, '0')
order by ano, mes

