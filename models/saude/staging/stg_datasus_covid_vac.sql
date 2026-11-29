{{ config(
    tags=['datasus', 'saúde', 'covid-19', 'pandemia', 'vacinação'],
    s3_data_dir=bucket() ~ '/staging/saude/parquet/'
) }}

WITH
recuperado_teste as (
    select
        state as uf,
        SUM(recovered) AS recuperado,
        SUM(suspects) AS suspeito,
        SUM(tests) AS teste
    from {{ ref('rfn_datasus_covid_vac') }}
    group by 1
),
-- Municipios
municipios AS (
    SELECT
        mun.cod_ibge,
        'MU' AS nivel,
        mun.vaccine AS vacina,
        mun.sex AS genero,
        mun.age AS faixa_etaria,
        SUM(mun.count) AS vacinado,
        SUM(br.recuperado) AS recuperado,
        SUM(br.suspeito) AS suspeito,
        SUM(br.teste) AS teste
    FROM {{ ref('rfn_datasus_covid_vac_mun') }} mun
    left join recuperado_teste br
    on mun.uf = br.uf
    GROUP BY 1, 3, 4, 5
),

-- Brasil
brasil AS (
    SELECT
        '76' AS cod_ibge,
        'BR' AS nivel,
        vacina,
        genero,
        faixa_etaria,
        SUM(vacinado) AS vacinado,
        SUM(recuperado) AS recuperado,
        SUM(suspeito) AS suspeito,
        SUM(teste) AS teste
    FROM municipios
    GROUP BY 3, 4, 5
),

-- Unidades Federativas
uf AS (
    SELECT
        substring(cast(cod_ibge AS varchar), 1, 2) AS cod_ibge,
        'UF' AS nivel,
        vacina,
        genero,
        faixa_etaria,
        SUM(vacinado) AS vacinado,
        SUM(recuperado) AS recuperado,
        SUM(suspeito) AS suspeito,
        SUM(teste) AS teste
    FROM municipios
    GROUP BY 1, 3, 4, 5
),

-- Cinco regiões brasileiras
regioes AS (
    SELECT
        substring(cast(cod_ibge AS varchar), 1, 1) AS cod_ibge,
        'REGIAO' AS nivel,
        vacina,
        genero,
        faixa_etaria,
        SUM(vacinado) AS vacinado,
        SUM(recuperado) AS recuperado,
        SUM(suspeito) AS suspeito,
        SUM(teste) AS teste
    FROM municipios
    GROUP BY 1, 3, 4, 5
),

br_regiao_uf_mun AS (
    SELECT * FROM brasil
    UNION ALL
    SELECT * FROM uf
    UNION ALL
    SELECT * FROM municipios
    UNION ALL
    SELECT * FROM regioes
),

faixa_total AS (
    SELECT
        cod_ibge,
        nivel,
        vacina,
        genero,
        'Total' AS faixa_etaria,
        SUM(vacinado) AS vacinado,
        SUM(recuperado) AS recuperado,
        SUM(suspeito) AS suspeito,
        SUM(teste) AS teste
    FROM br_regiao_uf_mun
    GROUP BY 1, 2, 3, 4, 5
),

main AS (
    SELECT * FROM br_regiao_uf_mun
    UNION ALL
    SELECT * FROM faixa_total
),

final as (
    select
        cod_ibge,
        nivel,
        faixa_etaria,
        SUM(vacinado) AS vacinado,
        SUM(recuperado) AS recuperado,
        SUM(suspeito) AS suspeito,
        SUM(teste) AS teste
    from main
    where faixa_etaria = 'Total'
    group by 1,2,3
)
SELECT
    *,
    cast(current_timestamp AS timestamp) AS refresh_dt
FROM final
