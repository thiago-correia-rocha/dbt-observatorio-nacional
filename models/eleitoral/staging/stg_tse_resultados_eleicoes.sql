{{ config(
        tags = ['eleitoral', 'tse', 'eleicoes'],
        s3_data_dir = bucket() ~ '/staging/eleitoral/tse/parquet/'
) }}

with

main as (
    select
        ano,
        turno,
        cd_tipo_eleicao,
        cd_eleicao,
        cd_cargo,
        ds_cargo,
        sg_uf,
        upper(trim(sg_ue)) as sg_ue,
        cod_ibge,
        cod_ibge_uf,
        cod_ibge_regiao,
        sq_candidato,
        nr_candidato,
        nm_urna_candidato,
        nr_partido,
        sg_partido,
        nm_partido,
        st_eleito_titular,
        qt_votos_nominais,
        qt_votos_nominais_validos
    from {{ ref('rfn_tse_resultados_eleicoes') }}
),

-- Expansão dos níveis geográficos
territorios as (

    -- MU
    select
        *,
        'MU' as nivel,
        cod_ibge as cod_territorio
    from main
    where cod_ibge is not null
      and sg_uf <> 'ZZ'

    union all

    -- UF
    select
        *,
        'UF' as nivel,
        cod_ibge_uf as cod_territorio
    from main
    where cod_ibge_uf is not null
      and sg_uf <> 'ZZ'

    union all

    -- REGIAO
    select
        *,
        'REGIAO' as nivel,
        cod_ibge_regiao as cod_territorio
    from main
    where cod_ibge_regiao is not null
      and sg_uf <> 'ZZ'

    union all

    -- BR (incluindo votos no exterior)
    select
        *,
        'BR' as nivel,
        '76' as cod_territorio
    from main

    union all

    -- EXTERIOR
    select
        *,
        'EXT' as nivel,
        'ZZ' as cod_territorio
    from main
    where sg_uf = 'ZZ'
),

-- Consolidação da votação por candidato
votacao as (
    select
        cod_territorio as cod_ibge,
        nivel,
        ano,
        turno,
        cd_tipo_eleicao,
        cd_eleicao,
        cd_cargo,
        sg_ue,
        sq_candidato,

        max(ds_cargo) as ds_cargo,
        max(nr_candidato) as nr_candidato,
        max(nm_urna_candidato) as nm_urna_candidato,
        max(nr_partido) as nr_partido,
        max(sg_partido) as sg_partido,
        max(nm_partido) as nm_partido,

        sum(qt_votos_nominais) as qtd_votos,
        sum(qt_votos_nominais_validos) as qtd_votos_validos,

        bool_or(
            coalesce(st_eleito_titular, false)
        ) as st_eleito_titular

    from territorios
    group by 1,2,3,4,5,6,7,8,9
),

-- Total de votos e ranking territorial
indicadores as (
    select
        *,

        sum(qtd_votos_validos) over (
            partition by
                cod_ibge,
                nivel,
                ano,
                turno,
                cd_tipo_eleicao,
                cd_eleicao,
                cd_cargo,
                sg_ue
        ) as total_votos_validos,

        dense_rank() over (
            partition by
                cod_ibge,
                nivel,
                ano,
                turno,
                cd_tipo_eleicao,
                cd_eleicao,
                cd_cargo,
                sg_ue
            order by qtd_votos_validos desc nulls last
        ) as ranking_votacao_territorio

    from votacao
)

select
    *,

    round(
        cast(qtd_votos_validos as double)
        / nullif(total_votos_validos, 0),
        6
    ) as votos_validos_perct,

    case
        when ranking_votacao_territorio = 1
            and qtd_votos_validos > 0
        then true
        else false
    end as st_mais_votado_territorio,

    cast(current_timestamp as timestamp) as refresh_dt

from indicadores