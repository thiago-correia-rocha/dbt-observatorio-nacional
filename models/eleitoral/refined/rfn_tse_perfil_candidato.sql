{{
    config(
        materialized = 'incremental',
        incremental_strategy = 'insert_overwrite',
        tags = ['eleitoral', 'tse', 'eleições', 'candidatos'],
        s3_data_dir = bucket() ~ '/refined/eleitoral/tse/parquet/',
        partitioned_by = ['ano', 'turno']
    )
}}

with

-- Deduplicação dos arquivos BR e UF
main as (
    select distinct *
    from {{ source('eleitoral', 'raw_tse_perfil_candidato') }}
),

md_tse_ibge as (
    select *
    from {{ ref('rfn_md_tse_ibge') }}
),

md_uf as (
    select distinct
        sg_uf,
        cod_ibge_uf,
        cod_ibge_regiao
    from md_tse_ibge
)

select
    dt_geracao,
    hh_geracao,
    ano_eleicao,
    cd_tipo_eleicao,
    nm_tipo_eleicao,
    nr_turno,
    cd_eleicao,
    ds_eleicao,
    dt_eleicao,
    tp_abrangencia,

    -- Território
    r.sg_uf,
    r.sg_ue,
    r.nm_ue,

    case
        when upper(trim(r.sg_ue)) = 'BR' then '76'
        when md.cod_ibge is not null then md.cod_ibge
        else uf.cod_ibge_uf
    end as cod_ibge,

    coalesce(
        md.cod_ibge_uf,
        uf.cod_ibge_uf
    ) as cod_ibge_uf,

    coalesce(
        md.cod_ibge_regiao,
        uf.cod_ibge_regiao
    ) as cod_ibge_regiao,

    case
        when upper(trim(r.sg_ue)) = 'BR' then 'BR'
        when md.cod_ibge is not null then 'MU'
        when uf.cod_ibge_uf is not null then 'UF'
    end as nivel,

    -- Candidato
    cd_cargo,
    ds_cargo,
    sq_candidato,
    nr_candidato,
    nm_candidato,
    nm_urna_candidato,
    nm_social_candidato,
    cd_situacao_candidatura,
    ds_situacao_candidatura,

    -- Partido, federação e coligação
    tp_agremiacao,
    nr_partido,
    sg_partido,
    nm_partido,
    nr_federacao,
    nm_federacao,
    sg_federacao,
    ds_composicao_federacao,
    sq_coligacao,
    nm_coligacao,
    ds_composicao_coligacao,

    -- Perfil demográfico
    sg_uf_nascimento,
    try_cast(trim(nr_idade_data_posse) as integer) as nr_idade_data_posse,

    cd_genero,
    ds_genero,

    cd_grau_instrucao,
    ds_grau_instrucao,

    cd_estado_civil,
    ds_estado_civil,

    cd_cor_raca,
    ds_cor_raca,

    cd_ocupacao,
    ds_ocupacao,

    -- Resultado eleitoral
    cd_sit_tot_turno,
    ds_sit_tot_turno,

    case
        when upper(trim(ds_sit_tot_turno)) in (
            'ELEITO',
            'ELEITO POR QP',
            'ELEITO POR MÉDIA'
        ) then true
        else false
    end as st_eleito,

    case
        when trim(cd_cargo) in ('1', '3', '5', '6', '7', '8')
         and upper(trim(ds_sit_tot_turno)) in (
            'ELEITO',
            'ELEITO POR QP',
            'ELEITO POR MÉDIA'
        ) then true
        else false
    end as st_eleito_titular,

    -- Informações complementares
    st_reeleicao,
    st_declarar_bens,
    vr_despesa_max_campanha,
    st_prest_contas,

    cast(current_timestamp as timestamp) as refresh_dt,

    -- Partições
    ano,
    turno

from main r

left join md_uf uf
    on upper(trim(r.sg_ue)) = uf.sg_uf

left join md_tse_ibge md
    on upper(trim(r.sg_uf)) = md.sg_uf
    and try_cast(trim(r.sg_ue) as int) = try_cast(md.cd_municipio_tse as int)