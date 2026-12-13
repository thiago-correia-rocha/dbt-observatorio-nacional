
{{
    config(
        tags = ['social','portal da transparência', 'benefícios', 'auxílio reconstrução'],
        s3_data_dir = bucket() ~ '/augmented/social/portal_transparencia/parquet/',
        post_hook = ["{{ exporta_portal_transparencia_json(this,'beneficio-reconstrucao',\"1=1 \", 'augmented') }}"]
    )
}}

with
main as (
    select
        stg.cod_ibge,
        stg.nivel,
        stg.beneficio,
        stg.ano,
        geo.descricao,
        stg.qtd_favorecido,
        round(cast(stg.qtd_favorecido as double)/ nullif(pop.pop_total, 0),4) as pop_favorecido_perct,
        stg.valor_parcela,
        stg.valor_medio_parcela,
        stg.qtd_municipios
    from {{ ref('stg_portal_transparencia_reconstrucao') }} stg
    left join {{ ref('dim_md_geo') }} geo
        on stg.cod_ibge = geo.cod_ibge
        and stg.nivel = geo.nivel
    left join {{ ref('stg_ibge_pop_censo') }} pop
        on stg.cod_ibge = pop.cod_ibge
        and stg.nivel = pop.nivel
        and pop.faixa_etaria = 'Total'
),

ranking_municipal as (
    select
        *,
        dense_rank() over (partition by substring(cod_ibge, 1, 2),ano,beneficio order by pop_favorecido_perct desc ) as ranking_estadual,
        cast(null as bigint) as ranking_nacional
    from main
    where nivel = 'MU'
),

ranking_regional as (
    select
        *,
        cast(null as bigint) as ranking_estadual,dense_rank() over (partition by nivel, ano, beneficio order by pop_favorecido_perct desc) as ranking_nacional
    from main
    where nivel = 'REGIAO'
),

ranking_uf as (
    select
        *,
        cast(null as bigint) as ranking_estadual,
        dense_rank() over (partition by nivel, ano, beneficio order by pop_favorecido_perct desc) as ranking_nacional
    from main
    where nivel = 'UF'
),

ranking_br as (
    select
        *,
        cast(null as bigint) as ranking_estadual,
        cast(null as bigint) as ranking_nacional
    from main
    where nivel = 'BR'
),

cte_union as (
    select * from ranking_municipal
    union all
    select * from ranking_regional
    union all
    select * from ranking_uf
    union all
    select * from ranking_br
),

final as (
	select
		atual.*,
		round((atual.pop_favorecido_perct - ref.pop_favorecido_perct) * 100, 2) as comparativo_beneficiario,
		round((atual.valor_medio_parcela / nullif(ref.valor_medio_parcela, 0) - 1) * 100,2) as comparativo_valor
	from cte_union atual
	left join cte_union ref
    on ref.ano = atual.ano
	and ref.cod_ibge =
    case
        when atual.nivel = 'MU'
            then substring(atual.cod_ibge, 1, 2)
        when atual.nivel in ('UF', 'REGIAO')
            then '76'
    end
    and ref.nivel = case
        when atual.nivel = 'MU' then 'UF'
        when atual.nivel in ('UF', 'REGIAO') then 'BR'
    end
    and ref.ano = atual.ano
    and ref.beneficio = atual.beneficio
)

select
    *,
    cast(current_timestamp as timestamp) as refresh_dt
from final
