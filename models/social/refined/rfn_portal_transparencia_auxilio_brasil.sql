{{
    config(
        materialized='incremental',
        incremental_strategy = 'insert_overwrite',
        tags = ['social','portal da transparência', 'benefícios', 'auxílio brasil'],
        s3_data_dir = bucket() ~ '/refined/social/portal_transparencia/parquet/',
        partitioned_by = ['ano','mes']
    )
}}


select
    siafi.cod_ibge ,
    ab.mes_competencia,
    ab.mes_referencia,
    ab.uf ,
    ab.codigo_municipio_siafi,
    ab.nome_municipio,
    ab.cpf_favorecido,
    ab.nis_favorecido,
    ab.valor_parcela,
    cast(current_timestamp as timestamp) as refresh_dt,
    ab.ano,
    ab.mes
from {{ source('social', 'raw_pt_auxilio_brasil') }}  ab
left join {{ source('master_data', 'raw_md_siafi_ibge') }} siafi
on lpad(trim(ab.codigo_municipio_siafi), 4, '0') = lpad(trim(siafi.cod_siafi), 4, '0')
where ano in ('2023')
order by ano, mes

