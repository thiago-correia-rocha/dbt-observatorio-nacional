{{ config(
        tags = ['eleitoral', 'tse', 'eleicoes', 'eleitos'],
        s3_data_dir = bucket() ~ '/staging/eleitoral/tse/parquet/'
) }}

with

perfil as (
    select *
    from {{ ref('stg_tse_perfil_candidato') }}
    where st_eleito_titular = true
),

resultados as (
    select *
    from {{ ref('stg_tse_resultados_eleicoes') }}
    where st_eleito_titular = true
),

-- Votação oficial na circunscrição eleitoral
main as (
    select
        p.*,

        r.qtd_votos,
        r.qtd_votos_validos,
        r.total_votos_validos,
        r.votos_validos_perct,
        r.ranking_votacao_territorio

    from perfil p

    left join resultados r
        on p.ano = r.ano
        and p.turno = r.turno
        and p.cd_eleicao = r.cd_eleicao
        and p.cd_cargo = r.cd_cargo
        and p.sg_ue = r.sg_ue
        and p.sq_candidato = r.sq_candidato
        and p.cod_ibge = r.cod_ibge
        and p.nivel = r.nivel
)

select
    *
from main