{{
    config(
        materialized='incremental',
        incremental_strategy = 'insert_overwrite',
        tags = ['social','portal da transparência', 'benefícios', 'auxílio emergencial'],
        s3_data_dir = bucket() ~ '/refined/social/portal_transparencia/parquet/',
        partitioned_by = ['ano','mes']
    )
}}


select
    ae.codigo_municipio_ibge as cod_ibge ,
    ae.mes_disponibilizacao as mes_referencia,
    ae.uf,
    ae.nome_municipio,
    ae.nis_beneficiario as nis_favorecido,
    ae.nome_beneficiario nome_favorecido,
    ae.valor_beneficio as valor_parcela,
    ae.cpf_beneficiario,
    ae.observacao,
    ae.enquadramento,
    cast(current_timestamp as timestamp) as refresh_dt,
    ae.ano,
    ae.mes
from {{ source('social', 'raw_pt_auxilio_emergencial') }}  ae
order by ano, mes

