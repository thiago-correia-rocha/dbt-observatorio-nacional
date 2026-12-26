{{ config(
        tags = ['eleitoral', 'tse', 'eleicoes', 'composicao partidaria'],
        s3_data_dir = bucket() ~ '/staging/eleitoral/tse/parquet/'
) }}

with

main as (
    select *
    from {{ ref('stg_tse_eleitos') }}
    where cd_cargo in ('5', '6', '7', '8')
),

-- Consolidação territorial
territorios as (

    -- BR
    select
        *,
        '76' as cod_territorio,
        'BR' as nivel_territorio
    from main

    union all

    -- REGIAO
    select
        *,
        cod_ibge_regiao as cod_territorio,
        'REGIAO' as nivel_territorio
    from main
    where cod_ibge_regiao is not null

    union all

    -- UF
    select
        *,
        cod_ibge_uf as cod_territorio,
        'UF' as nivel_territorio
    from main
    where cod_ibge_uf is not null
),

-- Cadeiras conquistadas por partido
composicao as (
    select
        cod_territorio as cod_ibge,
        nivel_territorio as nivel,
        ano,
        cd_tipo_eleicao,
        cd_cargo,
        nr_partido,
        sg_partido,

        max(ds_cargo) as ds_cargo,
        max(nm_partido) as nm_partido,

        count(distinct sq_candidato) as qtd_cadeiras,

        count(distinct case
            when tipo_eleicao_candidato = 'Quociente Partidário'
            then sq_candidato
        end) as qtd_eleitos_qp,

        count(distinct case
            when tipo_eleicao_candidato = 'Média'
            then sq_candidato
        end) as qtd_eleitos_media,

        count(distinct case
            when tipo_eleicao_candidato = 'Majoritário'
            then sq_candidato
        end) as qtd_eleitos_majoritario

    from territorios
    group by 1,2,3,4,5,6,7
),

-- Representatividade partidária
indicadores as (
    select
        *,

        sum(qtd_cadeiras) over (
            partition by
                cod_ibge,
                nivel,
                ano,
                cd_tipo_eleicao,
                cd_cargo
        ) as total_cadeiras,

        dense_rank() over (
            partition by
                cod_ibge,
                nivel,
                ano,
                cd_tipo_eleicao,
                cd_cargo
            order by qtd_cadeiras desc
        ) as ranking_partido

    from composicao
)

select
    *,

    round(
        cast(qtd_cadeiras as double)
        / nullif(total_cadeiras, 0),
        6
    ) as cadeiras_perct,

    cast(current_timestamp as timestamp) as refresh_dt

from indicadores