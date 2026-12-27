{{ config(
        tags = ['eleitoral', 'tse', 'eleicoes'],
        s3_data_dir = bucket() ~ '/augmented/eleitoral/tse/parquet/',
        post_hook = ["{{ exporta_tse_json(this,'resultados-eleicoes',\"1=1\",'augmented') }}"]
) }}

with

main as (
    select *
    from {{ ref('stg_tse_resultados_eleicoes') }}
    where cd_cargo in ('1', '3')
),

-- Identificação do turno em que ocorreu a eleição
turno_final as (
    select
        ano,
        cd_tipo_eleicao,
        cd_cargo,
        sg_ue,

        max(
            case
                when st_eleito_titular = true
                then try_cast(turno as integer)
            end
        ) as turno_final

    from main
    where nivel = 'BR'
    group by 1,2,3,4
),

-- Enriquecimento
final as (
    select
        m.cod_ibge,
        m.nivel,
        m.ano,
        m.turno,
        m.cd_tipo_eleicao,
        m.cd_eleicao,
        m.cd_cargo,
        m.ds_cargo,
        m.sg_ue,

        m.sq_candidato,
        m.nr_candidato,
        m.nm_urna_candidato,
        m.sg_partido,

        m.qtd_votos_validos,
        m.total_votos_validos,
        m.votos_validos_perct,

        m.ranking_votacao_territorio,
        m.st_eleito_titular,
        m.st_mais_votado_territorio,

        case
            when try_cast(m.turno as integer) = t.turno_final
                then true
            else false
        end as st_turno_final

    from main m

    left join turno_final t
        on m.ano = t.ano
        and m.cd_tipo_eleicao = t.cd_tipo_eleicao
        and m.cd_cargo = t.cd_cargo
        and m.sg_ue = t.sg_ue
)

select
    a.*,
    case when a.nivel = 'EXT' then 'Exterior' else geo.descricao end as descricao,
    cast(current_timestamp as timestamp) as refresh_dt
from final a
left join {{ ref('dim_md_geo') }} geo
    on a.cod_ibge = geo.cod_ibge
    and a.nivel = geo.nivel
