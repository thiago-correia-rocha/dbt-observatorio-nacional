{{
    config(
        materialized='table',
        tags = ['social','portal da transparência', 'benefícios', 'bolsa família'],
        s3_data_dir = bucket() ~ '/refined/social/portal_transparencia/parquet/',
        partitioned_by = ['ano','mes']
    )
}}


select
    siafi.cod_ibge ,
    bolsa.mes_competencia ,
    bolsa.mes_referencia ,
    bolsa.uf,
    bolsa.codigo_municipio_siafi ,
    bolsa.nome_municipio ,
    bolsa.cpf_favorecido ,
    bolsa.nis_favorecido ,
    bolsa.nome_favorecido ,
    bolsa.valor_parcela ,
    cast(current_timestamp as timestamp) as refresh_dt,
    substring(mes_competencia, 1,4) as ano,
    substring(mes_competencia, 5,2) as mes
from {{ source('social', 'raw_pt_novo_bolsa') }}  bolsa
left join {{ source('master_data', 'raw_md_siafi_ibge') }} siafi
on lpad(trim(bolsa.codigo_municipio_siafi), 4, '0') = lpad(trim(siafi.cod_siafi), 4, '0')
order by ano, mes

