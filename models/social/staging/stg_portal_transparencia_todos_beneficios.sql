{{ config(
        tags = ['social','portal da transparência', 'benefícios'],
        s3_data_dir = bucket() ~ '/staging/social/portal_transparencia/parquet/'
) }}

{% set beneficios = [
    ('novo_bolsa', 'bolsa_familia'),
    ('bpc', 'bpc'),
    ('peti', 'peti'),
    ('pe_de_meia', 'pe_de_meia'),
    ('auxilio_brasil', 'auxilio_brasil'),
    ('gas_povo', 'gas_povo'),
    ('safra', 'garantia_safra'),
    ('defeso', 'seguro_defeso'),
    ('emergencial', 'auxilio_emergencial'),
    ('reconstrucao', 'auxilio_reconstrucao')
] %}

with

-- Consolidação dos benefícios
main as (

    {% for modelo, beneficio in beneficios %}

    select
        cod_ibge,
        nivel,
        ano,
        '{{ beneficio }}' as beneficio,
        qtd_favorecido,
        valor_parcela
    from {{ ref('stg_portal_transparencia_' ~ modelo) }}

    {% if not loop.last %}
    union all
    {% endif %}

    {% endfor %}

),

-- Total de benefícios por território e ano
total as (

    select
        cod_ibge,
        nivel,
        ano,
        sum(coalesce(qtd_favorecido, 0)) as qtd_favorecido,
        sum(coalesce(valor_parcela, 0)) as valor_parcela
    from main
    group by 1,2,3

),

-- Detalhamento dos benefícios
detalhamento as (

    select
        cod_ibge,
        nivel,
        ano,

        {% for modelo, beneficio in beneficios %}

        sum(
            case
                when beneficio = '{{ beneficio }}'
                then coalesce(valor_parcela, 0)
                else 0
            end
        ) as {{ beneficio }}_valor,

        sum(
            case
                when beneficio = '{{ beneficio }}'
                then coalesce(qtd_favorecido, 0)
                else 0
            end
        ) as {{ beneficio }}_benef

        {% if not loop.last %},{% endif %}

        {% endfor %}

    from main
    group by 1,2,3

),

-- Consolidação
final as (

    select
        t.cod_ibge,
        t.nivel,
        t.ano,

        t.valor_parcela,
        t.qtd_favorecido,

        {% for modelo, beneficio in beneficios %}

        d.{{ beneficio }}_valor,
        d.{{ beneficio }}_benef,

        cast(d.{{ beneficio }}_valor as double)
            / nullif(t.valor_parcela, 0)
            as {{ beneficio }}_valor_perct,

        cast(d.{{ beneficio }}_benef as double)
            / nullif(t.qtd_favorecido, 0)
            as {{ beneficio }}_benef_perct

        {% if not loop.last %},{% endif %}

        {% endfor %}

    from total t

    inner join detalhamento d
        on t.cod_ibge = d.cod_ibge
        and t.nivel = d.nivel
        and t.ano = d.ano

)

select
    *,
    cast(current_timestamp as timestamp) as refresh_dt
from final