{{
    config(
        materialized = 'incremental',
        incremental_strategy = 'insert_overwrite',
        tags = ['eleitoral', 'tse', 'eleições', 'resultados'],
        s3_data_dir = bucket() ~ '/refined/eleitoral/tse/parquet/',
        partitioned_by = ['ano', 'turno']
    )
}}

with

-- Deduplicação dos arquivos BR e UF
main as (
    select distinct *
    from {{ source('eleitoral', 'raw_tse_resultados_eleicoes') }}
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
    r.cd_municipio,
    r.nm_municipio,
    r.nr_zona,

    md.cod_ibge,
    uf.cod_ibge_uf,
    uf.cod_ibge_regiao,

    -- Candidato
    cd_cargo,
    ds_cargo,
    sq_candidato,
    nr_candidato,
    nm_candidato,
    nm_urna_candidato,
    nm_social_candidato,

    -- Situação da candidatura
    cd_situacao_candidatura,
    ds_situacao_candidatura,
    cd_detalhe_situacao_cand,
    ds_detalhe_situacao_cand,
    cd_situacao_julgamento,
    ds_situacao_julgamento,
    cd_situacao_cassacao,
    ds_situacao_cassacao,
    cd_situacao_dconst_diploma,
    ds_situacao_dconst_diploma,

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

    -- Votação
    st_voto_em_transito,
    try_cast(trim(qt_votos_nominais) as bigint) as qt_votos_nominais,
    nm_tipo_destinacao_votos,
    try_cast(trim(qt_votos_nominais_validos) as bigint) as qt_votos_nominais_validos,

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

    cast(current_timestamp as timestamp) as refresh_dt,

    -- Partições
    ano,
    turno

from main r

left join md_tse_ibge md
    on upper(trim(r.sg_uf)) = md.sg_uf
    and try_cast(trim(r.cd_municipio) as integer) =
        try_cast(trim(md.cd_municipio_tse) as integer)

left join md_uf uf
    on upper(trim(r.sg_uf)) = uf.sg_uf