{{ config(
    tags = ['ibge','demografia','população','favela'],
    s3_data_dir = bucket() ~ '/staging/demografia/ibge/parquet/'
) }}

with
----------------------------------F     A   V   E   L   A ---------------------------------------------------------------
---MAIN CTE
cte_favela as (
select
*
from {{ ref('rfn_ibge_pop_fav') }}
),

---UNPIVOT DAS MULHERES
mulheres_favela as (
    select
        cod_ibge,
        unpivot.faixa_etaria,
        unpivot.mulheres_fav

    from cte_favela
    cross join unnest(
        array [
             'Total',
             '0-4',
             '5-9',
             '10-14',
             '15-19',
             '20-24',
             '25-29',
             '30-34',
             '35-39',
             '40-44',
             '45-49',
             '50-54',
             '55-59',
             '60-64',
             '65-69',
             '70-74',
             '75-79',
             '80-84',
             '85-89',
             '90-94',
             '95-99',
             '100-mais'
        ],
        array[
            mulheres_total,
            mulheres_0_4_anos,
            mulheres_5_9_anos,
            mulheres_10_14_anos,
            mulheres_15_19_anos,
            mulheres_20_24_anos,
            mulheres_25_29_anos,
            mulheres_30_34_anos,
            mulheres_35_39_anos,
            mulheres_40_44_anos,
            mulheres_45_49_anos,
            mulheres_50_54_anos,
            mulheres_55_59_anos,
            mulheres_60_64_anos,
            mulheres_65_69_anos,
            mulheres_70_74_anos,
            mulheres_75_79_anos,
            mulheres_80_84_anos,
            mulheres_85_89_anos,
            mulheres_90_94_anos,
            mulheres_95_99_anos,
            mulheres_100_mais_anos
        ]
    ) as unpivot(faixa_etaria,mulheres_fav)
),

---UNPIVOT DAS HOMENS
homens_favela as (
    select
        cod_ibge,
        unpivot.faixa_etaria,
        unpivot.homens_fav

    from cte_favela
    cross join unnest(
        array [
             'Total',
             '0-4',
             '5-9',
             '10-14',
             '15-19',
             '20-24',
             '25-29',
             '30-34',
             '35-39',
             '40-44',
             '45-49',
             '50-54',
             '55-59',
             '60-64',
             '65-69',
             '70-74',
             '75-79',
             '80-84',
             '85-89',
             '90-94',
             '95-99',
             '100-mais'
        ],
        array[
            homens_total,
            homens_0_4_anos,
            homens_5_9_anos,
            homens_10_14_anos,
            homens_15_19_anos,
            homens_20_24_anos,
            homens_25_29_anos,
            homens_30_34_anos,
            homens_35_39_anos,
            homens_40_44_anos,
            homens_45_49_anos,
            homens_50_54_anos,
            homens_55_59_anos,
            homens_60_64_anos,
            homens_65_69_anos,
            homens_70_74_anos,
            homens_75_79_anos,
            homens_80_84_anos,
            homens_85_89_anos,
            homens_90_94_anos,
            homens_95_99_anos,
            homens_100_mais_anos
        ]
    ) as unpivot(faixa_etaria,homens_fav)
),


----CTE FINAL DOS DADOS DE FAVELA
favela as (
select
    m.cod_ibge,
    'MU' as nivel,
    m.faixa_etaria,
    h.homens_fav + m.mulheres_fav as pop_fav,
    h.homens_fav as homens_pop_fav,
    m.mulheres_fav as mulheres_pop_fav
from mulheres_favela m
inner join homens_favela h
on  m.cod_ibge =  h.cod_ibge
and m.faixa_etaria = h.faixa_etaria
),

uf as (
select
    substring(cod_ibge, 1,2) as cod_ibge,
    'UF' as nivel,
    fav.faixa_etaria,
    sum(fav.pop_fav) as pop_fav,
    sum(fav.mulheres_pop_fav) as mulheres_pop_fav,
    sum(fav.homens_pop_fav) as homens_pop_fav
from favela fav
group by 1,3
),

regiao as (
select
    substring(cod_ibge, 1,1) as cod_ibge,
    'REGIAO' as nivel,
    fav.faixa_etaria,
    sum(fav.pop_fav) as pop_fav,
    sum(fav.mulheres_pop_fav) as mulheres_pop_fav,
    sum(fav.homens_pop_fav) as homens_pop_fav
from favela fav
group by 1,3
),
brasil as (
select
    '76' as cod_ibge,
    'BR' as nivel,
    fav.faixa_etaria,
    sum(fav.pop_fav) as pop_fav,
    sum(fav.mulheres_pop_fav) as mulheres_pop_fav,
    sum(fav.homens_pop_fav) as homens_pop_fav
from favela fav
group by 3
),
cte_union as (
    select * from uf union all
    select * from regiao union all
    select * from brasil union all
    select * from favela
),
percts as (
    select
        fav.*,
        round(cast(fav.pop_fav as double) / cast(pop.pop_total as double),5) as pop_fav_perct,
        round(cast(fav.mulheres_pop_fav as double) / cast(pop.mulheres_pop as double),4) as mulheres_pop_fav_perct,
        round(cast(fav.homens_pop_fav as double) / cast(pop.homens_pop as double),4) as homens_pop_fav_perct
    from cte_union fav
    left join {{ ref('stg_ibge_pop_censo') }} pop
    on pop.cod_ibge = fav.cod_ibge
    and pop.nivel = fav.nivel
    and pop.faixa_etaria = fav.faixa_etaria
),
ranking_geral as (
    select
        *,
        dense_rank() over (partition by nivel, faixa_etaria order by pop_fav_perct desc) as ranking_nacional
    from percts
),
ranking_municipios as (
    select
        *,
        dense_rank() over (partition by substring(cod_ibge, 1, 2), faixa_etaria order by pop_fav_perct desc) as ranking_estadual,
        cast(null as bigint) as ranking_nacional
    from percts
    where nivel = 'MU'
),
ranking as (
    select
        r.*,
        m.ranking_estadual
    from ranking_geral r
    left join ranking_municipios m
        on r.cod_ibge = m.cod_ibge
       and r.faixa_etaria = m.faixa_etaria
       and r.nivel = 'MU'
),
grupos_etarios as (
    select
        cod_ibge,
        nivel,
        sum(case when try_cast(split_part(faixa_etaria, '-', 1) as integer) between 0 and 14 then  pop_fav else 0 end) as pop_criancas,
        sum(case when try_cast(split_part(faixa_etaria, '-', 1) as integer) between 15 and 29 then pop_fav else 0 end) as pop_jovens,
        sum(case when try_cast(split_part(faixa_etaria, '-', 1) as integer) between 30 and 64 then pop_fav else 0 end) as pop_adultos,
        sum(case when try_cast(split_part(faixa_etaria, '-', 1) as integer) >= 65 then pop_fav else 0 end) as pop_idosos
    from ranking
    where faixa_etaria <> 'Total'
    group by cod_ibge, nivel
),
final as (
    select
        f.*,
        case when f.faixa_etaria = 'Total' then g.pop_criancas end as pop_fav_criancas,
        case when f.faixa_etaria = 'Total' then round(cast(g.pop_criancas as double) / nullif(f.pop_fav, 0), 4) end as pop_fav_criancas_perct,
        case when f.faixa_etaria = 'Total' then g.pop_jovens end as pop_fav_jovens,
        case when f.faixa_etaria = 'Total' then round(cast(g.pop_jovens as double) / nullif(f.pop_fav, 0), 4) end as pop_fav_jovens_perct,
        case when f.faixa_etaria = 'Total' then g.pop_adultos end as pop_fav_adultos,
        case when f.faixa_etaria = 'Total' then round(cast(g.pop_adultos as double) / nullif(f.pop_fav, 0), 4) end as pop_fav_adultos_perct,
        case when f.faixa_etaria = 'Total' then g.pop_idosos end as pop_fav_idosos,
        case when f.faixa_etaria = 'Total' then round(cast(g.pop_idosos as double) / nullif(f.pop_fav, 0), 4) end as pop_fav_idosos_perct
    from ranking f
    left join grupos_etarios g
        on f.cod_ibge = g.cod_ibge
        and f.nivel = g.nivel
)
select
    *,
    cast(current_timestamp as timestamp) as refresh_dt
from final

