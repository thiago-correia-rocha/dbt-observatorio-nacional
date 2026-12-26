{{ config(
        tags = ['eleitoral', 'tse', 'eleicoes', 'perfil candidato'],
        s3_data_dir = bucket() ~ '/staging/eleitoral/tse/parquet/'
) }}

with

main as (
    select
        cod_ibge,
        nivel,
        cod_ibge_uf,
        cod_ibge_regiao,
        ano,
        turno,
        cd_tipo_eleicao,
        cd_eleicao,
        cd_cargo,
        ds_cargo,
        sg_uf,
        upper(trim(sg_ue)) as sg_ue,

        sq_candidato,
        nr_candidato,
        nm_candidato,
        nm_urna_candidato,

        nr_partido,
        sg_partido,
        nm_partido,

        nr_federacao,
        sg_federacao,

        cd_genero,
        ds_genero,
        cd_cor_raca,
        ds_cor_raca,
        cd_grau_instrucao,
        ds_grau_instrucao,
        cd_estado_civil,
        ds_estado_civil,
        cd_ocupacao,
        ds_ocupacao,

        nr_idade_data_posse,
        sg_uf_nascimento,

        st_reeleicao,
        st_declarar_bens,
        st_prest_contas,

        cd_sit_tot_turno,
        ds_sit_tot_turno,
        st_eleito_titular

    from {{ ref('rfn_tse_perfil_candidato') }}
),

-- Última participação do candidato na eleição
ultimo_turno as (
    select
        *,
        row_number() over (
            partition by
                ano,
                cd_tipo_eleicao,
                sg_ue,
                cd_cargo,
                sq_candidato
            order by
                try_cast(turno as integer) desc,
                try_cast(cd_eleicao as bigint) desc
        ) as rn
    from main
),

-- Enriquecimento do perfil
perfil as (
    select
        *,

        case
            when nr_idade_data_posse between 18 and 29
                then '18 a 29 anos'
            when nr_idade_data_posse between 30 and 39
                then '30 a 39 anos'
            when nr_idade_data_posse between 40 and 49
                then '40 a 49 anos'
            when nr_idade_data_posse between 50 and 59
                then '50 a 59 anos'
            when nr_idade_data_posse between 60 and 69
                then '60 a 69 anos'
            when nr_idade_data_posse >= 70
                then '70 anos ou mais'
            else 'Não informado'
        end as faixa_etaria,

        case
            when upper(trim(ds_sit_tot_turno)) = 'ELEITO POR QP'
                then 'Quociente Partidário'
            when upper(trim(ds_sit_tot_turno)) = 'ELEITO POR MÉDIA'
                then 'Média'
            when upper(trim(ds_sit_tot_turno)) = 'ELEITO'
                and st_eleito_titular
                then 'Majoritário'
        end as tipo_eleicao_candidato

    from ultimo_turno
    where rn = 1
)

select
    *,
    cast(current_timestamp as timestamp) as refresh_dt
from perfil