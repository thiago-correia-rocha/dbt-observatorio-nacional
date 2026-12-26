{{ config(
        tags = ['social','portal da transparência', 'benefícios'],
        s3_data_dir = bucket() ~ '/augmented/social/portal_transparencia/parquet/',
        post_hook = ["{{ exporta_portal_transparencia_json(this,'beneficio-todos',\"1=1 \", 'augmented') }}"]
) }}

with

main as (
    select *
    from {{ ref('stg_portal_transparencia_todos_beneficios') }}
),

-- População e descrição territorial
-- Adaptar para a mesma fonte demográfica das nossas AUGs individuais
populacao as (
    select
        pop.cod_ibge,
        pop.nivel,
        loc.descricao,
        pop.pop_total as populacao
    from {{ ref('stg_ibge_pop_censo') }} pop
    left join {{ ref('dim_md_geo') }} loc
    on  pop.cod_ibge = loc.cod_ibge
    and pop.nivel = loc.nivel
    where pop.faixa_etaria = 'Total'
),

-- Enriquecimento demográfico
enriquecimento as (
    select
        m.*,
        p.populacao,
        p.descricao,
        round(cast(m.qtd_favorecido as double) / nullif(p.populacao, 0), 4 ) as pop_favorecido_perct,
        m.valor_parcela / nullif(m.qtd_favorecido, 0) as valor_medio_parcela
    from main m
    left join populacao p
        on m.cod_ibge = p.cod_ibge
        and m.nivel = p.nivel

),

-- Série histórica
historico as (
    select
        *,
        lag(valor_parcela) over (partition by cod_ibge, nivel order by ano ) as valor_ano_anterior,
        lag(qtd_favorecido) over ( partition by cod_ibge, nivel order by ano) as vinculos_ano_anterior,
        lag(ano) over (partition by cod_ibge, nivel  order by ano) as ano_anterior
    from enriquecimento

),

-- Rankings nacionais e estaduais
ranking as (
    select
        *,
        case
            when nivel in ('UF', 'MU', 'REGIAO')
            then dense_rank() over (partition by ano, nivel order by pop_favorecido_perct desc)
        end as ranking_nacional,
        case
            when nivel = 'MU'
            then dense_rank() over (partition by ano, nivel, substring(cod_ibge, 1, 2) order by pop_favorecido_perct desc)
        end as ranking_estadual,
        case
            when nivel in ('UF', 'MU', 'REGIAO')
            then dense_rank() over (partition by ano, nivel order by valor_parcela desc)
        end as ranking_nacional_valor,
        case
            when nivel = 'MU'
            then dense_rank() over (partition by ano, nivel, substring(cod_ibge, 1, 2) order by valor_parcela desc)
        end as ranking_estadual_valor
    from historico

)

select
    *,
    case
        when try_cast(ano as integer) - try_cast(ano_anterior as integer) = 1
        then (valor_parcela - valor_ano_anterior) / nullif(valor_ano_anterior, 0)
    end as comparativo_valor,
    case
        when try_cast(ano as integer) - try_cast(ano_anterior as integer) = 1
        then
            cast(qtd_favorecido - vinculos_ano_anterior as double) / nullif(vinculos_ano_anterior, 0)
    end as comparativo_vinculos
from ranking