{{
    config(
        tags = ['ibge','população','alfabetização','cor e raça','favela','faixa etária', 'povo originário','religião'],
        s3_data_dir = bucket() ~ '/augmented/demografia/ibge/parquet/',
        post_hook =  ["{{ exporta_ibge_json(this,'populacao-religiao',\"faixa_etaria = 'Total'\", 'augmented') }}",
                      "{{ exporta_ibge_json(this,'populacao-cor',\"faixa_etaria = 'Total'\",'augmented') }}",
                      "{{ exporta_ibge_json(this,'populacao-povos-indigena',\"1=1\",'augmented') }}",
                      "{{ exporta_ibge_json(this,'populacao-povos-indigena-total',\"faixa_etaria = 'Total'\",'augmented') }}",
                      "{{ exporta_ibge_json(this,'populacao-povos-quilombola',\"1=1\",'augmented') }}",
                      "{{ exporta_ibge_json(this,'populacao-povos-quilombola-total',\"faixa_etaria = 'Total'\",'augmented') }}",
                      "{{ exporta_ibge_json(this,'populacao-geral-total',\"faixa_etaria = 'Total'\",'augmented') }}",
                      "{{ exporta_ibge_json(this,'populacao-geral',\"1=1\",'augmented') }}",
                      "{{ exporta_ibge_json(this,'populacao-favelas-total',\"faixa_etaria = 'Total'\",'augmented') }}",
                      "{{ exporta_ibge_json(this,'populacao-favelas',\"1=1\",'augmented') }}"
                     ]
    )
}}


select
    --Localização e Faixa etária
    loc.cod_ibge,
    loc.nivel,
    loc.descricao,
    pop.faixa_etaria,

    --Demografia Principal
    pop.pop_total,
    pop.mulheres_pop,
    pop.mulheres_pop_perct,
    pop.homens_pop,
    pop.homens_pop_perct,
    pop.ranking_nacional as pop_ranking_nacional,
    pop.ranking_estadual as pop_ranking_estadual,
    pop.pop_perct as pop_perct,

    --Grupos etários (apenas faixa_etaria = 'Total', calculados na STG)
    pop.pop_criancas,
    pop.pop_criancas_perct,
    pop.pop_jovens,
    pop.pop_jovens_perct,
    pop.pop_adultos,
    pop.pop_adultos_perct,
    pop.pop_idosos,
    pop.pop_idosos_perct,

    case
        when pop.pop_total != 0
        then round(cast(pop.pop_total  as double) / cast(hab.col_total as double),2)
        else 0
    end as pop_per_dom,

    --Cor e Raça
    round(cast(cor.branca as double) / pop.pop_total, 4) as branca_perct,
    round(cast(cor.preta as double) / pop.pop_total, 4) as preta_perct,
    round(cast(cor.amarela as double) / pop.pop_total, 4) as amarela_perct,
    round(cast(cor.parda as double) / pop.pop_total, 4) as parda_perct,
    round(cast(cor.indigena as double) / pop.pop_total, 4) as indigena_perct,


    --Alfabetização
    cast(alfa.total_alfa as double) as pop_alfa,
    alfa.total_alfa_perct as pop_alfa_perc,
    alfa.mulheres_alfa as mulheres_alfa,
    alfa.mulheres_alfa_perct as mulheres_alfa_perct,
    alfa.homens_alfa as homens_alfa,
    alfa.homens_alfa_perct as homens_alfa_perct,
    alfa.ranking as alfa_ranking,


    --Favela
    fav.pop_fav,

    --Grupos etários (apenas faixa_etaria = 'Total', calculados na STG)
    fav.pop_fav_criancas,
    fav.pop_fav_criancas_perct,
    round(cast(fav.pop_fav_criancas as double) / cast(pop.pop_criancas as double),4) as pop_fav_criancas_perct_total,
    fav.pop_fav_jovens,
    fav.pop_fav_jovens_perct,
    round(cast(fav.pop_fav_jovens as double) / cast(pop.pop_jovens as double),4) as pop_fav_jovens_perct_total,
    fav.pop_fav_adultos,
    fav.pop_fav_adultos_perct,
    round(cast(fav.pop_fav_adultos as double) / cast(pop.pop_adultos as double),4) as pop_fav_adultos_perct_total,
    fav.pop_fav_idosos,
    fav.pop_fav_idosos_perct,
    round(cast(fav.pop_fav_idosos as double) / cast(pop.pop_idosos as double),4) as pop_fav_idosos_perct_total,

    fav.pop_fav_perct,
    fav.mulheres_pop_fav,
    fav.mulheres_pop_fav_perct,
    fav.homens_pop_fav,
    round(cast(homens_pop_fav as double) / cast(pop_total as double),4) as homens_pop_fav_perct,
    case
        when fav.pop_fav != 0
        then round(cast(fav.pop_fav  as double) / cast(hab_fav.domicilios_fav as double),2)
        else 0
    end as fav_pop_per_dom,
    hab_fav.domicilios_fav,
    fav.ranking_estadual as fav_ranking_estadual,
    fav.ranking_nacional as fav_ranking_nacional,

-- Povos Originários
    ind_total + quilo_total as pov_total,

    -- Indígenas
    ind_total,
    round(try_cast(ind_total as double)/ nullif(cast(pop_total as double), 0), 5) as ind_total_perct,
    ind_em_terras_total,
    ind_em_terras_total_perct,
    ind_fora_terras_total,
    ind_fora_terras_total_perct,
    ind_homens,
    ind_homens_perct,
    ind_em_terras_homens,
    ind_fora_terras_homens,
    ind_mulheres,
    ind_mulheres_perct,
    ind_em_terras_mulheres,
    ind_fora_terras_mulheres,
    pov.ind_ranking_nacional,
    pov.ind_ranking_estadual,

    -- Quilombolas
    quilo_total,
    round(try_cast(quilo_total as double)/ nullif(cast(pop_total as double), 0), 5) as quilo_total_perct,
    quilo_em_terras,
    quilo_em_terras_perct,
    quilo_fora_terras,
    quilo_fora_terras_perct,
    quilo_homens,
    quilo_homens_perct,
    quilo_em_terras_homens,
    quilo_fora_terras_homens,
    quilo_mulheres,
    quilo_mulheres_perct,
    quilo_em_terras_mulheres,
    quilo_fora_terras_mulheres,
    pov.quilo_ranking_nacional,
    pov.quilo_ranking_estadual,

    --Religiões
    rel.total as rel_total,
    rel.totalcatolica_perct as rel_totalcatolica_perct,
    rel.totalevangelica_perct as rel_totalevangelica_perct,
    rel.total_cristao_perct as rel_total_cristao_perct,
    rel.totalespirita_perct as rel_totalespirita_perct,
    rel.totalumbanda_perct as rel_totalumbanda_perct,
    rel.totaltradind_perct as rel_totaltradind_perct,
    rel.totaloutras_perct as rel_totaloutras_perct,
    rel.totalateu_perct as rel_totalateu_perct,
    rel.totalnaosabe_perct as rel_totalnaosabe_perct,
    rel.totalsd_perct as rel_totalsd_perct,


    cast(current_timestamp as timestamp) as refresh_dt

from {{ ref('stg_ibge_pop_censo') }} pop

left join {{ ref('stg_ibge_pop_fav') }} fav
on pop.cod_ibge = fav.cod_ibge
and pop.nivel = fav.nivel
and pop.faixa_etaria = fav.faixa_etaria

left join {{ ref('stg_ibge_alfa') }} alfa
on pop.cod_ibge = alfa.cod_ibge
and pop.nivel = alfa.nivel
and pop.faixa_etaria = alfa.faixa_etaria

left join {{ ref('dim_md_geo') }} loc
on  pop.cod_ibge = loc.cod_ibge
and pop.nivel = loc.nivel

left join {{ ref('stg_ibge_hab') }} hab
on pop.cod_ibge = hab.cod_ibge
and pop.nivel = hab.nivel
and pop.faixa_etaria = 'Total'

left join {{ ref('stg_ibge_hab_fav') }} hab_fav
on pop.cod_ibge = hab_fav.cod_ibge
and pop.nivel = hab_fav.nivel
and pop.faixa_etaria = 'Total'

left join {{ ref('stg_ibge_pop_pov') }} pov
on pop.cod_ibge = pov.cod_ibge
and pop.nivel = pov.nivel
and pop.faixa_etaria = pov.faixa_etaria

left join {{ ref('stg_ibge_pop_rel') }} rel
on pop.cod_ibge = rel.cod_ibge
and pop.nivel = rel.nivel
and pop.faixa_etaria = 'Total'

left join {{ ref('stg_ibge_pop_cor') }} cor
on pop.cod_ibge = cor.cod_ibge
and pop.nivel = cor.nivel
and pop.faixa_etaria = 'Total'

order by
case nivel
    when 'BR' then 1
    when 'REGIAO' then 2
    when 'UF' then 3
    when 'MU' then 4
    else 5
end,
descricao asc
