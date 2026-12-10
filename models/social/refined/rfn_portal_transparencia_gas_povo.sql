{{
    config(
        materialized='incremental',
        incremental_strategy = 'insert_overwrite',
        tags = ['social','portal da transparência', 'benefícios', 'gás do povo'],
        s3_data_dir = bucket() ~ '/refined/social/portal_transparencia/parquet/',
        partitioned_by = ['ano','mes']
    )
}}


select
    siafi.cod_ibge ,
    gp.mes_referencia,
    gp.uf,
    gp.codigo_municipio_siafi,
    gp.nome_municipio,
    gp.cpf_beneficiario,
    gp.nome_favorecido,
    gp.cnpj_estabelecimento,
    gp.estabelecimento,
    gp.quantidade_de_pessoas_na_familia,
    gp.periodo_validade_vale_meses,
    gp.data_inicio_vigencia_vale,
    gp.data_fim_vigencia_vale,
    gp.data_retirada_vale,
    gp.valor_beneficio,
    cast(current_timestamp as timestamp) as refresh_dt,
    gp.ano,
    gp.mes
from {{ source('social', 'raw_pt_gas_do_povo') }}  gp
left join {{ source('master_data', 'raw_md_siafi_ibge') }} siafi
on lpad(trim(gp.codigo_municipio_siafi), 4, '0') = lpad(trim(siafi.cod_siafi), 4, '0')
order by ano, mes

