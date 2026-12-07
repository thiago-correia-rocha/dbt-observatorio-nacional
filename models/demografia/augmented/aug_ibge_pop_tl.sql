
{{
    config(
        tags = ['ibge','população','linha do tempo'],
        s3_data_dir = bucket() ~ '/augmented/demografia/ibge/parquet/',
        post_hook = ["{{ exporta_ibge_json(this,'populacao-tl',\"1=1\",'augmented') }}"]
    )
}}

with
hist as (
    select
        loc.cod_ibge,
        loc.nivel,
        loc.descricao,
        cast(pop.ano as varchar) as ano,
        cast(pop.pop_total as bigint) as pop_total
    from {{ ref('stg_ibge_pop_hist') }} pop
    inner join {{ ref('dim_md_geo') }} loc
        on pop.descricao = loc.descricao
        and pop.nivel = loc.nivel
    where try_cast(pop.ano as integer) < 2022
),

censo as (
    select
        loc.cod_ibge,
        loc.nivel,
        loc.descricao,
        '2022' as ano,
        cast(pop.pop_total as bigint) as pop_total
    from {{ ref('stg_ibge_pop_censo') }} pop
    inner join {{ ref('dim_md_geo') }} loc
        on pop.cod_ibge = loc.cod_ibge
        and pop.nivel = loc.nivel
    where pop.faixa_etaria = 'Total'
),

atual as (
    select
        loc.cod_ibge,
        loc.nivel,
        loc.descricao,
        cast(pop.ano as varchar) as ano,
        cast(pop.pop_total as bigint) as pop_total
    from {{ ref('stg_ibge_pop_atual') }} pop
    inner join {{ ref('dim_md_geo') }} loc
        on pop.cod_ibge = loc.cod_ibge
        and pop.nivel = loc.nivel
    where try_cast(pop.ano as integer) > 2022
),

-- Histórico + Censo + estimativas oficiais
main as (
    select * from hist
    union all
    select * from censo
    union all
    select * from atual
),

-- Referência para as diferenças populacionais
comparativo as (
    select
        *,
        case
            when cast(ano as integer) > 2022 then
                max(
                    case when ano = '2022' then pop_total end
                ) over (partition by cod_ibge, nivel)
            else
                lag(pop_total) over (
                    partition by cod_ibge, nivel
                    order by cast(ano as integer)
                )
        end as pop_ref
    from main
),

-- Última população histórica anterior ao Censo
historico_base as (
    select
        cod_ibge,
        nivel,
        max(cast(ano as integer)) as ano_base,
        max_by(pop_total, cast(ano as integer)) as pop_base
    from hist
    group by cod_ibge, nivel
),

-- Taxa média anual de crescimento até 2022
taxas as (
    select
        c.cod_ibge,
        c.nivel,
        c.descricao,
        c.pop_total as pop_censo,

        power(
            cast(c.pop_total as double)
            / nullif(cast(h.pop_base as double), 0),
            1.0 / nullif(2022 - h.ano_base, 0)
        ) - 1 as taxa_provavel

    from censo c
    left join historico_base h
        on c.cod_ibge = h.cod_ibge
        and c.nivel = h.nivel
),

-- Projeções: 2022 até 2030
projecoes as (
    select
        t.cod_ibge,
        t.nivel,
        t.descricao,
        cast(a.ano as varchar) as ano,

        case
            when a.ano = 2022 then t.pop_censo
            when t.taxa_provavel is not null then
                cast(round(
                    t.pop_censo * power(
                        1 + t.taxa_provavel + 0.01,
                        a.ano - 2022
                    )
                ) as bigint)
        end as pop_otimista,

        case
            when a.ano = 2022 then t.pop_censo
            when t.taxa_provavel is not null then
                cast(round(
                    t.pop_censo * power(
                        1 + t.taxa_provavel,
                        a.ano - 2022
                    )
                ) as bigint)
        end as pop_provavel,

        case
            when a.ano = 2022 then t.pop_censo
            when t.taxa_provavel is not null then
                cast(round(
                    t.pop_censo * power(
                        1 + t.taxa_provavel - 0.01,
                        a.ano - 2022
                    )
                ) as bigint)
        end as pop_pessimista

    from taxas t
    cross join unnest(sequence(2022, 2030)) as a(ano)
),

-- Junta as observações reais às projeções
final as (
    select
        coalesce(m.cod_ibge, p.cod_ibge) as cod_ibge,
        coalesce(m.nivel, p.nivel) as nivel,
        coalesce(m.descricao, p.descricao) as descricao,
        coalesce(m.ano, p.ano) as ano,

        m.pop_total,

        m.pop_total - m.pop_ref as pop_total_dif,

        round(
            cast(m.pop_total - m.pop_ref as double)
            / nullif(cast(m.pop_ref as double), 0),
            4
        ) as pop_total_dif_perct,

        p.pop_otimista,
        p.pop_provavel,
        p.pop_pessimista

    from comparativo m
    full outer join projecoes p
        on m.cod_ibge = p.cod_ibge
        and m.nivel = p.nivel
        and m.ano = p.ano
)

select
    *,
    cast(current_timestamp as timestamp) as refresh_dt
from final
