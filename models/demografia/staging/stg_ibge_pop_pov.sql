{{ config(
    tags = ['ibge','demografia','população','povo originário'],
    s3_data_dir = bucket() ~ '/staging/demografia/ibge/parquet/'
) }}

with
-- DIMENSÃO GEOGRÁFICA
geo as (
    select distinct
        cast(cod_ibge as varchar) as cod_ibge,
        nivel,
        descricao
    from {{ ref('dim_md_geo') }}
),

---------------------------------- I N D Í G E N A S ----------------------------------
-- Nova RFN: população por sexo e faixa etária (MU)
ind_faixas as (
    select
        'ind' as povo,
        cast(cod_ibge as varchar) as cod_ibge,
        faixa_etaria,
        cast(total as bigint) as total,
        cast(homens as bigint) as homens,
        cast(mulheres as bigint) as mulheres,
        cast(null as bigint) as em_terras,
        cast(null as bigint) as fora_terras,
        cast(null as bigint) as em_terras_homens,
        cast(null as bigint) as fora_terras_homens,
        cast(null as bigint) as em_terras_mulheres,
        cast(null as bigint) as fora_terras_mulheres
    from {{ ref('rfn_ibge_pop_ind_genero') }}
    where faixa_etaria <> 'Total'
),

-- RFN anterior: localização territorial de todas as idades (UF/MU)
ind_localizacao as (
    select
        'ind' as povo,
        cast(loc.cod_ibge as varchar) as cod_ibge,
        ind.nivel,
        sum(case when ind.localizacao = 'Em terras indígenas' then ind.total end) as em_terras,
        sum(case when ind.localizacao = 'Fora de terras indígenas' then ind.total end) as fora_terras,
        sum(case when ind.localizacao = 'Em terras indígenas' then ind.homens end) as em_terras_homens,
        sum(case when ind.localizacao = 'Fora de terras indígenas' then ind.homens end) as fora_terras_homens,
        sum(case when ind.localizacao = 'Em terras indígenas' then ind.mulheres end) as em_terras_mulheres,
        sum(case when ind.localizacao = 'Fora de terras indígenas' then ind.mulheres end) as fora_terras_mulheres
    from {{ ref('rfn_ibge_pop_ind') }} ind

    left join {{ ref('rfn_ibge_local') }} loc
    on ind.cep = loc.municipio
    and ind.nivel = loc.nivel

    where
        ind.nivel in ('UF', 'MU')
    group by 1, 2, 3
),

---------------------------------- Q U I L O M B O L A S ----------------------------------
-- Nova RFN: população por sexo, idade e localização territorial (MU)
quilo_faixas_geo as (
    select
        mun.cod_ibge,
        b.uf,
        b.municipio,
        b.faixa_etaria,
        b.total,
        b.homens,
        b.mulheres,
        b.total_em_terras,
        b.total_fora_terras,
        b.homens_em_terras,
        b.homens_fora_terras,
        b.mulheres_em_terras,
        b.mulheres_fora_terras
    from {{ ref('rfn_ibge_pop_quilo_genero') }} b
    left join geo uf
        on uf.nivel = 'UF'
        and upper(trim(b.uf)) = upper(trim(uf.descricao))
    left join geo mun
        on mun.nivel = 'MU'
        and substring(mun.cod_ibge, 1, 2) = uf.cod_ibge
        --and lower(trim(b.municipio)) = lower(trim(mun.descricao))
        and b.cod_ibge = mun.cod_ibge
    where b.faixa_etaria <> 'Total'
),

quilo_faixas as (
    select
        'quilo' as povo,
        cod_ibge,
        faixa_etaria,
        cast(total as bigint) as total,
        cast(homens as bigint) as homens,
        cast(mulheres as bigint) as mulheres,
        cast(total_em_terras as bigint) as em_terras,
        cast(total_fora_terras as bigint) as fora_terras,
        cast(homens_em_terras as bigint) as em_terras_homens,
        cast(homens_fora_terras as bigint) as fora_terras_homens,
        cast(mulheres_em_terras as bigint) as em_terras_mulheres,
        cast(mulheres_fora_terras as bigint) as fora_terras_mulheres
    from quilo_faixas_geo
),

-- RFN anterior: fallback APENAS para os totais territoriais indisponíveis
-- na nova fonte (X). Não fornece nem substitui dados por faixa etária/sexo.
quilo_localizacao as (
    select
        'quilo' as povo,
        cast(cod_ibge as varchar) as cod_ibge,
        nivel,
        cast(em_territorio_quilombola as bigint) as em_terras,
        cast(fora_territorio_quilombola as bigint) as fora_terras,
        cast(null as bigint) as em_terras_homens,
        cast(null as bigint) as fora_terras_homens,
        cast(null as bigint) as em_terras_mulheres,
        cast(null as bigint) as fora_terras_mulheres
    from {{ ref('rfn_ibge_pop_quilo') }}
    where nivel in ('BR', 'UF', 'MU')
),

---------------------------------- A G R E G A Ç Õ E S ----------------------------------
-- Uma única base municipal, com a mesma estrutura para os dois povos.
faixas_mu as (
    select * from ind_faixas
    union all
    select * from quilo_faixas
),

-- Cada faixa é consolidada em MU, UF, REGIAO e BR.
-- Total é calculado a partir das faixas disjuntas, nunca somado ao Total da RAW.
faixas_expandidas as (
    select
        b.povo,
        case n.nivel
            when 'MU' then b.cod_ibge
            when 'UF' then substring(b.cod_ibge, 1, 2)
            when 'REGIAO' then substring(b.cod_ibge, 1, 1)
            when 'BR' then '76'
        end as cod_ibge,
        n.nivel,
        f.faixa_etaria,
        b.total,
        b.homens,
        b.mulheres,
        b.em_terras,
        b.fora_terras,
        b.em_terras_homens,
        b.fora_terras_homens,
        b.em_terras_mulheres,
        b.fora_terras_mulheres
    from faixas_mu b
    cross join unnest(array['MU', 'UF', 'REGIAO', 'BR']) as n(nivel)
    cross join unnest(array[b.faixa_etaria, 'Total']) as f(faixa_etaria)
),

-- Não publicar somas territoriais parciais como completas.
faixas_agregadas as (
    select
        povo,
        cod_ibge,
        nivel,
        faixa_etaria,
        sum(total) as total,
        sum(homens) as homens,
        sum(mulheres) as mulheres,
        case when count(*) = count(em_terras) then sum(em_terras) end as em_terras,
        case when count(*) = count(fora_terras) then sum(fora_terras) end as fora_terras,
        case when count(*) = count(em_terras_homens) then sum(em_terras_homens) end as em_terras_homens,
        case when count(*) = count(fora_terras_homens) then sum(fora_terras_homens) end as fora_terras_homens,
        case when count(*) = count(em_terras_mulheres) then sum(em_terras_mulheres) end as em_terras_mulheres,
        case when count(*) = count(fora_terras_mulheres) then sum(fora_terras_mulheres) end as fora_terras_mulheres
    from faixas_expandidas
    group by 1, 2, 3, 4
),

-- Localização territorial de todas as idades, das fontes anteriores.
localizacao_base as (
    select * from ind_localizacao
    union all
    select * from quilo_localizacao
),

localizacao_agregada as (
    select
        b.povo,
        case n.nivel
            when 'REGIAO' then substring(b.cod_ibge, 1, 1)
            when 'BR' then '76'
        end as cod_ibge,
        n.nivel,
        case when count(*) = count(b.em_terras) then sum(b.em_terras) end as em_terras,
        case when count(*) = count(b.fora_terras) then sum(b.fora_terras) end as fora_terras,
        case when count(*) = count(b.em_terras_homens) then sum(b.em_terras_homens) end as em_terras_homens,
        case when count(*) = count(b.fora_terras_homens) then sum(b.fora_terras_homens) end as fora_terras_homens,
        case when count(*) = count(b.em_terras_mulheres) then sum(b.em_terras_mulheres) end as em_terras_mulheres,
        case when count(*) = count(b.fora_terras_mulheres) then sum(b.fora_terras_mulheres) end as fora_terras_mulheres
    from localizacao_base b
    cross join unnest(array['REGIAO', 'BR']) as n(nivel)
    where b.nivel = 'UF'
    group by 1, 2, 3
),

-- Se a fonte anterior já contém BR, manter o seu valor direto.
localizacao_total as (
    select * from localizacao_base
    union all
    select a.*
    from localizacao_agregada a
    where not exists (
        select 1
        from localizacao_base b
        where b.povo = a.povo
          and b.cod_ibge = a.cod_ibge
          and b.nivel = a.nivel
    )
),

-- O join de localização é EXCLUSIVO da categoria Total.
-- Em indígenas, idade x localização não está disponível na nova RFN.
-- Em quilombolas, a nova RFN é prioritária; a anterior complementa apenas Total.
povos as (
    select
        a.povo,
        a.cod_ibge,
        a.nivel,
        a.faixa_etaria,
        a.total,
        a.homens,
        a.mulheres,
        coalesce(a.em_terras, l.em_terras) as em_terras,
        coalesce(a.fora_terras, l.fora_terras) as fora_terras,
        coalesce(a.em_terras_homens, l.em_terras_homens) as em_terras_homens,
        coalesce(a.fora_terras_homens, l.fora_terras_homens) as fora_terras_homens,
        coalesce(a.em_terras_mulheres, l.em_terras_mulheres) as em_terras_mulheres,
        coalesce(a.fora_terras_mulheres, l.fora_terras_mulheres) as fora_terras_mulheres
    from faixas_agregadas a
    left join localizacao_total l
        on a.povo = l.povo
        and a.cod_ibge = l.cod_ibge
        and a.nivel = l.nivel
        and a.faixa_etaria = 'Total'
),

ind_final as (
    select * from povos where povo = 'ind'
),

quilo_final as (
    select * from povos where povo = 'quilo'
),
final as (
select
    coalesce(quilo.cod_ibge, ind.cod_ibge) as cod_ibge,
    coalesce(quilo.nivel, ind.nivel) as nivel,
    ind.total as ind_total,
    ind.em_terras as ind_em_terras_total,
    case when ind.total = 0 and ind.em_terras is not null then 0e0
        else round(cast(ind.em_terras as double) / nullif(ind.total, 0), 4)
    end as ind_em_terras_total_perct,
    ind.fora_terras as ind_fora_terras_total,
    case when ind.total = 0 and ind.fora_terras is not null then 0e0
        else round(cast(ind.fora_terras as double) / nullif(ind.total, 0), 4)
    end as ind_fora_terras_total_perct,
    ind.homens as ind_homens,
    case when ind.total = 0 then 0e0
        else round(cast(ind.homens as double) / nullif(ind.total, 0), 4)
    end as ind_homens_perct,
    ind.em_terras_homens as ind_em_terras_homens,
    ind.fora_terras_homens as ind_fora_terras_homens,
    ind.mulheres as ind_mulheres,
    case when ind.total = 0 then 0e0
        else round(cast(ind.mulheres as double) / nullif(ind.total, 0), 4)
    end as ind_mulheres_perct,
    ind.em_terras_mulheres as ind_em_terras_mulheres,
    ind.fora_terras_mulheres as ind_fora_terras_mulheres,
    quilo.total as quilo_total,
    quilo.em_terras as quilo_em_terras,
    round(cast(quilo.em_terras as double) / nullif(quilo.total, 0), 4) as quilo_em_terras_perct,
    quilo.fora_terras as quilo_fora_terras,
    round(cast(quilo.fora_terras as double) / nullif(quilo.total, 0), 4) as quilo_fora_terras_perct,
    coalesce(quilo.faixa_etaria, ind.faixa_etaria) as faixa_etaria,
    quilo.homens as quilo_homens,
    round(cast(quilo.homens as double) / nullif(quilo.total, 0), 4) as quilo_homens_perct,
    quilo.em_terras_homens as quilo_em_terras_homens,
    quilo.fora_terras_homens as quilo_fora_terras_homens,
    quilo.mulheres as quilo_mulheres,
    round(cast(quilo.mulheres as double) / nullif(quilo.total, 0), 4) as quilo_mulheres_perct,
    quilo.em_terras_mulheres as quilo_em_terras_mulheres,
    quilo.fora_terras_mulheres as quilo_fora_terras_mulheres,

    -- RANKING POPULAÇÃO INDÍGENA
    case when ind.total is not null then
        dense_rank() over (
            partition by ind.nivel, ind.faixa_etaria
            order by ind.total desc nulls last
        )
    end as ind_ranking_nacional,

    case when ind.nivel = 'MU' and ind.total is not null then
        dense_rank() over (
            partition by ind.nivel,
                         substring(ind.cod_ibge, 1, 2),
                         ind.faixa_etaria
            order by ind.total desc nulls last
        )
    end as ind_ranking_estadual,

    -- RANKING POPULAÇÃO QUILOMBOLA
    case when quilo.total is not null then
        dense_rank() over (
            partition by quilo.nivel, quilo.faixa_etaria
            order by quilo.total desc nulls last
        )
    end as quilo_ranking_nacional,

    case when quilo.nivel = 'MU' and quilo.total is not null then
        dense_rank() over (
            partition by quilo.nivel,
                         substring(quilo.cod_ibge, 1, 2),
                         quilo.faixa_etaria
            order by quilo.total desc nulls last
        )
    end as quilo_ranking_estadual
from quilo_final quilo
full outer join ind_final ind
    on quilo.cod_ibge = ind.cod_ibge
    and quilo.nivel = ind.nivel
    and quilo.faixa_etaria = ind.faixa_etaria
)

select
    *,
    cast(current_timestamp as timestamp) as refresh_dt
from final