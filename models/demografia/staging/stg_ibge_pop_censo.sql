{{ config(
    tags = ['ibge','demografia','população'],
    s3_data_dir = bucket() ~ '/staging/demografia/ibge/parquet/'
) }}

with
----------------------------------P     O   P   U   L   A   Ç   Ã   O---------------------------------------------------
---MAIN CTE
main_cte as (
select
    *
from {{ ref('rfn_ibge_pop') }}
),

----OS DADOS NÃO POSSUEM FAIXA ETÁRIA 15-19 ANOS. ESSA CTE CALCULA
cte_faixa_faltante as (
    select
        *,

        mulheres_total - (
            mulheres_0_4_anos +
            mulheres_5_9_anos +
            mulheres_10_14_anos +
            mulheres_20_24_anos +
            mulheres_25_29_anos +
            mulheres_30_34_anos +
            mulheres_35_39_anos +
            mulheres_40_44_anos +
            mulheres_45_49_anos +
            mulheres_50_54_anos +
            mulheres_55_59_anos +
            mulheres_60_64_anos +
            mulheres_65_69_anos +
            mulheres_70_74_anos +
            mulheres_75_79_anos +
            mulheres_80_84_anos +
            mulheres_85_89_anos +
            mulheres_90_94_anos +
            mulheres_95_99_anos +
            mulheres_100_mais_anos
        ) as mulheres_15_19_anos,

        homens_total - (
            homens_0_4_anos +
            homens_5_9_anos +
            homens_10_14_anos +
            homens_20_24_anos +
            homens_25_29_anos +
            homens_30_34_anos +
            homens_35_39_anos +
            homens_40_44_anos +
            homens_45_49_anos +
            homens_50_54_anos +
            homens_55_59_anos +
            homens_60_64_anos +
            homens_65_69_anos +
            homens_70_74_anos +
            homens_75_79_anos +
            homens_80_84_anos +
            homens_85_89_anos +
            homens_90_94_anos +
            homens_95_99_anos +
            homens_100_mais_anos
        ) as homens_15_19_anos

    from main_cte
),

---UNPIVOT DAS MULHERES
mulheres as (
    select
        faixa.cod_ibge,
        faixa.nivel,
        unpivot.faixa_etaria,
        unpivot.mulheres

    from cte_faixa_faltante faixa
    cross join unnest (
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
        array [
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
    ) as unpivot (faixa_etaria,mulheres)

),

---UNPIVOT DAS HOMENS
homens as (
    select
        faixa.cod_ibge,
        faixa.nivel,
        unpivot.faixa_etaria,
        unpivot.homens

    from cte_faixa_faltante faixa
    cross join unnest (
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
        array [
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
    ) as unpivot (faixa_etaria,homens)

),

----CTE FINAL DOS DADOS
populacao as (
select
    m.cod_ibge,
    m.nivel,
    m.faixa_etaria,
    h.homens + m.mulheres as pop_total,
    m.mulheres as mulheres_pop,
    case
        when h.homens != 0 and m.mulheres != 0
        then round( cast(m.mulheres as double) / (h.homens + m.mulheres),4)
        else 0
    end    as mulheres_pop_perct,
    h.homens as homens_pop,
    case
        when h.homens != 0 and m.mulheres != 0
        then round( cast(h.homens as double) / (h.homens + m.mulheres),4)
        else 0
    end    as homens_pop_perct
from mulheres m
inner join homens h
on  m.cod_ibge =  h.cod_ibge
and m.nivel = h.nivel
and m.faixa_etaria = h.faixa_etaria
),


norte as (
select
    '1' as cod_ibge,
    'REGIAO' as nivel,
    faixa_etaria,
    sum(pop_total) as pop_total,
    sum(mulheres_pop) as mulheres_pop,
    round(cast(sum(mulheres_pop) as double) / sum(pop_total),4) as mulheres_pop_perct,
    sum(homens_pop) as homens_pop,
    round(cast(sum(homens_pop) as double) / sum(pop_total),4) as homens_pop_perct
from populacao
where nivel = 'UF'
and cod_ibge in ('11', '12', '13', '14', '15', '16', '17')
group by faixa_etaria
),

nordeste as (
select
    '2' as cod_ibge,
    'REGIAO' as nivel,
    faixa_etaria,
    sum(pop_total) as pop_total,
    sum(mulheres_pop) as mulheres_pop,
    round(cast(sum(mulheres_pop) as double) / sum(pop_total),4) as mulheres_pop_perct,
    sum(homens_pop) as homens_pop,
    round(cast(sum(homens_pop) as double) / sum(pop_total),4) as homens_pop_perct
from populacao
where nivel = 'UF'
and cod_ibge in ('21', '22', '23', '24', '25', '26', '27', '28', '29')
group by faixa_etaria
),

centro_oeste as (
select
    '5' as cod_ibge,
    'REGIAO' as nivel,
    faixa_etaria,
    sum(pop_total) as pop_total,
    sum(mulheres_pop) as mulheres_pop,
    round(cast(sum(mulheres_pop) as double) / sum(pop_total),4) as mulheres_pop_perct,
    sum(homens_pop) as homens_pop,
    round(cast(sum(homens_pop) as double) / sum(pop_total),4) as homens_pop_perct
from populacao
where nivel = 'UF'
and cod_ibge in ('50', '51', '52', '53')
group by faixa_etaria
),

sul as (
select
    '4' as cod_ibge,
    'REGIAO' as nivel,
    faixa_etaria,
    sum(pop_total) as pop_total,
    sum(mulheres_pop) as mulheres_pop,
    round(cast(sum(mulheres_pop) as double) / sum(pop_total),4) as mulheres_pop_perct,
    sum(homens_pop) as homens_pop,
    round(cast(sum(homens_pop) as double) / sum(pop_total),4) as homens_pop_perct
from populacao
where nivel = 'UF'
and cod_ibge in ('41', '42', '43')
group by faixa_etaria
),

sudeste as (
select
    '3' as cod_ibge,
    'REGIAO' as nivel,
    faixa_etaria,
    sum(pop_total) as pop_total,
    sum(mulheres_pop) as mulheres_pop,
    round(cast(sum(mulheres_pop) as double) / sum(pop_total),4) as mulheres_pop_perct,
    sum(homens_pop) as homens_pop,
    round(cast(sum(homens_pop) as double) / sum(pop_total),4) as homens_pop_perct
from populacao
where nivel = 'UF'
and cod_ibge in ('31', '32', '33', '35')
group by faixa_etaria
),

cte_union as (
select * from populacao union all
select * from norte union all
select * from nordeste union all
select * from sudeste union all
select * from sul union all
select * from centro_oeste
),
ranking_geral as (
    select
        *,
        dense_rank() over (partition by nivel, faixa_etaria order by pop_total desc) as ranking_nacional
    from cte_union
),
ranking_municipios as (
    select
        *,
        dense_rank() over (partition by substring(cod_ibge, 1, 2), faixa_etaria order by pop_total desc) as ranking_estadual,
        cast(null as bigint) as ranking_nacional
    from cte_union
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
perct_pop_regiao as (
    select
        cod_ibge,
        faixa_etaria,
        round(cast(sum(pop_total) as double)/(select sum(pop_total) from ranking where nivel = 'BR' and faixa_etaria = 'Total'), 4) as pop_perct
    from ranking
    where nivel = 'REGIAO' and faixa_etaria = 'Total'
    group by cod_ibge,faixa_etaria
),
perct_pop_uf as (
    select
        cod_ibge,
        faixa_etaria,
        round(cast(sum(pop_total) as double )/(select sum(pop_total) from ranking where nivel = 'BR' and faixa_etaria = 'Total'), 4) as pop_perct
    from ranking
    where nivel = 'UF' and faixa_etaria = 'Total'
    group by cod_ibge,faixa_etaria
),
perct_pop_mu as (
    select
        r.cod_ibge,
        r.faixa_etaria,
        round(
            cast(sum(r.pop_total) as double precision) /
                (select sum(pop_total)from ranking where nivel = 'UF' and faixa_etaria = 'Total'
                  and cast(cod_ibge as varchar) = substr(cast(r.cod_ibge as varchar), 1, 2)
                ),
            4
        ) as pop_perct
    from ranking r
    where r.nivel = 'MU' and r.faixa_etaria = 'Total'
    group by r.cod_ibge, r.faixa_etaria
),
perct_pop as (
    select * from perct_pop_regiao union all
    select * from perct_pop_uf union all
    select * from perct_pop_mu
),
final as (
select
    ranking.*,
    perct.pop_perct
from ranking
left join perct_pop perct
on ranking.cod_ibge = perct.cod_ibge
and ranking.faixa_etaria = perct.faixa_etaria
),

-- Grupos etários para os indicadores da pirâmide
-- Cada território terá valores apenas na linha faixa_etaria = 'Total'
grupos_etarios as (
    select
        cod_ibge,
        nivel,
        sum(case when try_cast(split_part(faixa_etaria, '-', 1) as integer) between 0 and 14 then pop_total else 0 end) as pop_criancas,
        sum(case when try_cast(split_part(faixa_etaria, '-', 1) as integer) between 15 and 29 then pop_total else 0 end) as pop_jovens,
        sum(case when try_cast(split_part(faixa_etaria, '-', 1) as integer) between 30 and 64 then pop_total else 0 end) as pop_adultos,
        sum(case when try_cast(split_part(faixa_etaria, '-', 1) as integer) >= 65 then pop_total else 0 end) as pop_idosos
    from final
    where faixa_etaria <> 'Total'
    group by cod_ibge, nivel
)

select
    f.*,
    case when f.faixa_etaria = 'Total' then g.pop_criancas end as pop_criancas,
    case when f.faixa_etaria = 'Total' then round(cast(g.pop_criancas as double) / nullif(f.pop_total, 0), 4) end as pop_criancas_perct,
    case when f.faixa_etaria = 'Total' then g.pop_jovens end as pop_jovens,
    case when f.faixa_etaria = 'Total' then round(cast(g.pop_jovens as double) / nullif(f.pop_total, 0), 4) end as pop_jovens_perct,
    case when f.faixa_etaria = 'Total' then g.pop_adultos end as pop_adultos,
    case when f.faixa_etaria = 'Total' then round(cast(g.pop_adultos as double) / nullif(f.pop_total, 0), 4) end as pop_adultos_perct,
    case when f.faixa_etaria = 'Total' then g.pop_idosos end as pop_idosos,
    case when f.faixa_etaria = 'Total' then round(cast(g.pop_idosos as double) / nullif(f.pop_total, 0), 4) end as pop_idosos_perct,
    cast(current_timestamp as timestamp) as refresh_dt
from final f
left join grupos_etarios g
    on f.cod_ibge = g.cod_ibge
    and f.nivel = g.nivel
