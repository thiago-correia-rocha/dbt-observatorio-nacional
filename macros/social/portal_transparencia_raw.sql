{% macro portal_transparencia_raw() %}
    {% call statement() %}
        create database if not exists social;
    {% endcall %}


    {% call statement('drop_raw_pt_auxilio_brasil') %}
        drop table if exists social.raw_pt_auxilio_brasil;
    {% endcall %}

    {% call statement('create_raw_pt_auxilio_brasil') %}
        create external table if not exists social.raw_pt_auxilio_brasil (
            mes_competencia string,
            mes_referencia string,
            uf string,
            codigo_municipio_siafi string,
            nome_municipio string,
            cpf_favorecido string,
            nis_favorecido string,
            nome_favorecido string,
            data_saque string,
            valor_parcela string
        )
        partitioned by (
            ano string,
            mes string
        )
        stored as parquet
        location 's3://observatorio-nacional-fs/raw/social/portal_transparencia/parquet/auxilio-brasil/'
        tblproperties (
            'projection.enabled' = 'true',
            'projection.ano.type' = 'integer',
            'projection.ano.range' = '2020,2035',
            'projection.mes.type' = 'integer',
            'projection.mes.range' = '1,12',
            'projection.mes.digits' = '2',
            'storage.location.template' = 's3://observatorio-nacional-fs/raw/social/portal_transparencia/parquet/auxilio-brasil/ano=${ano}/mes=${mes}/'
        )
    {% endcall %}

    {% call statement('repair_raw_pt_auxilio_brasil') %}
        msck repair table social.raw_pt_auxilio_brasil;
    {% endcall %}


    {% call statement('drop_raw_pt_auxilio_emergencial') %}
        drop table if exists social.raw_pt_auxilio_emergencial;
    {% endcall %}

    {% call statement('create_raw_pt_auxilio_emergencial') %}
        create external table if not exists social.raw_pt_auxilio_emergencial (
            mes_disponibilizacao string,
            uf string,
            codigo_municipio_ibge string,
            nome_municipio string,
            nis_beneficiario string,
            cpf_beneficiario string,
            nome_beneficiario string,
            nis_responsavel string,
            cpf_responsavel string,
            nome_responsavel string,
            enquadramento string,
            parcela string,
            observacao string,
            valor_beneficio string
        )
        partitioned by (
            ano string,
            mes string
        )
        stored as parquet
        location 's3://observatorio-nacional-fs/raw/social/portal_transparencia/parquet/auxilio-emergencial/'
        tblproperties (
            'projection.enabled' = 'true',
            'projection.ano.type' = 'integer',
            'projection.ano.range' = '2020,2035',
            'projection.mes.type' = 'integer',
            'projection.mes.range' = '1,12',
            'projection.mes.digits' = '2',
            'storage.location.template' = 's3://observatorio-nacional-fs/raw/social/portal_transparencia/parquet/auxilio-emergencial/ano=${ano}/mes=${mes}/'
        )
    {% endcall %}

    {% call statement('repair_raw_pt_auxilio_emergencial') %}
        msck repair table social.raw_pt_auxilio_emergencial;
    {% endcall %}


    {% call statement('drop_raw_pt_bpc') %}
        drop table if exists social.raw_pt_bpc;
    {% endcall %}

    {% call statement('create_raw_pt_bpc') %}
        create external table if not exists social.raw_pt_bpc (
            mes_competencia string,
            mes_referencia string,
            uf string,
            codigo_municipio_siafi string,
            nome_municipio string,
            nis_beneficiario string,
            cpf_beneficiario string,
            nome_beneficiario string,
            nis_representante_legal string,
            cpf_representante_legal string,
            nome_representante_legal string,
            numero_beneficio string,
            beneficio_concedido_judicialmente string,
            valor_parcela string
        )
        partitioned by (
            ano string,
            mes string
        )
        stored as parquet
        location 's3://observatorio-nacional-fs/raw/social/portal_transparencia/parquet/bpc/'
        tblproperties (
            'projection.enabled' = 'true',
            'projection.ano.type' = 'integer',
            'projection.ano.range' = '2020,2035',
            'projection.mes.type' = 'integer',
            'projection.mes.range' = '1,12',
            'projection.mes.digits' = '2',
            'storage.location.template' = 's3://observatorio-nacional-fs/raw/social/portal_transparencia/parquet/bpc/ano=${ano}/mes=${mes}/'
        )
    {% endcall %}

    {% call statement('repair_raw_pt_bpc') %}
        msck repair table social.raw_pt_bpc;
    {% endcall %}


    {% call statement('drop_raw_pt_garantia_safra') %}
        drop table if exists social.raw_pt_garantia_safra;
    {% endcall %}

    {% call statement('create_raw_pt_garantia_safra') %}
        create external table if not exists social.raw_pt_garantia_safra (
            mes_referencia string,
            uf string,
            codigo_municipio_siafi string,
            nome_municipio string,
            nis_favorecido string,
            nome_favorecido string,
            valor_parcela string
        )
        partitioned by (
            ano string,
            mes string
        )
        stored as parquet
        location 's3://observatorio-nacional-fs/raw/social/portal_transparencia/parquet/garantia-safra/'
        tblproperties (
            'projection.enabled' = 'true',
            'projection.ano.type' = 'integer',
            'projection.ano.range' = '2020,2035',
            'projection.mes.type' = 'integer',
            'projection.mes.range' = '1,12',
            'projection.mes.digits' = '2',
            'storage.location.template' = 's3://observatorio-nacional-fs/raw/social/portal_transparencia/parquet/garantia-safra/ano=${ano}/mes=${mes}/'
        )
    {% endcall %}

    {% call statement('repair_raw_pt_garantia_safra') %}
        msck repair table social.raw_pt_garantia_safra;
    {% endcall %}


    {% call statement('drop_raw_pt_gas_do_povo') %}
        drop table if exists social.raw_pt_gas_do_povo;
    {% endcall %}

    {% call statement('create_raw_pt_gas_do_povo') %}
        create external table if not exists social.raw_pt_gas_do_povo (
            mes_referencia string,
            uf string,
            codigo_municipio_siafi string,
            nome_municipio string,
            cpf_beneficiario string,
            nome_favorecido string,
            cnpj_estabelecimento string,
            estabelecimento string,
            quantidade_de_pessoas_na_familia string,
            periodo_validade_vale_meses string,
            data_inicio_vigencia_vale string,
            data_fim_vigencia_vale string,
            data_retirada_vale string,
            valor_beneficio string
        )
        partitioned by (
            ano string,
            mes string
        )
        stored as parquet
        location 's3://observatorio-nacional-fs/raw/social/portal_transparencia/parquet/gas-do-povo/'
        tblproperties (
            'projection.enabled' = 'true',
            'projection.ano.type' = 'integer',
            'projection.ano.range' = '2020,2035',
            'projection.mes.type' = 'integer',
            'projection.mes.range' = '1,12',
            'projection.mes.digits' = '2',
            'storage.location.template' = 's3://observatorio-nacional-fs/raw/social/portal_transparencia/parquet/gas-do-povo/ano=${ano}/mes=${mes}/'
        )
    {% endcall %}

    {% call statement('repair_raw_pt_gas_do_povo') %}
        msck repair table social.raw_pt_gas_do_povo;
    {% endcall %}


    {% call statement('drop_raw_pt_novo_bolsa') %}
        drop table if exists social.raw_pt_novo_bolsa;
    {% endcall %}

    {% call statement('create_raw_pt_novo_bolsa') %}
        create external table if not exists social.raw_pt_novo_bolsa (
            mes_competencia string,
            mes_referencia string,
            uf string,
            codigo_municipio_siafi string,
            nome_municipio string,
            cpf_favorecido string,
            nis_favorecido string,
            nome_favorecido string,
            valor_parcela string
        )
        partitioned by (
            ano string,
            mes string
        )
        stored as parquet
        location 's3://observatorio-nacional-fs/raw/social/portal_transparencia/parquet/novo-bolsa-familia/'
        tblproperties (
            'projection.enabled' = 'true',
            'projection.ano.type' = 'integer',
            'projection.ano.range' = '2020,2035',
            'projection.mes.type' = 'integer',
            'projection.mes.range' = '1,12',
            'projection.mes.digits' = '2',
            'storage.location.template' = 's3://observatorio-nacional-fs/raw/social/portal_transparencia/parquet/novo-bolsa-familia/ano=${ano}/mes=${mes}/'
        )
    {% endcall %}

    {% call statement('repair_raw_pt_novo_bolsa') %}
        msck repair table social.raw_pt_novo_bolsa;
    {% endcall %}

    {% call statement('drop_raw_pt_peti') %}
        drop table if exists social.raw_pt_peti;
    {% endcall %}

    {% call statement('create_raw_pt_peti') %}
    create external table if not exists social.raw_pt_peti (
        mes_referencia string,
        uf string,
        codigo_siafi_municipio string,
        nome_municipio string,
        nis_favorecido string,
        nome_favorecido string,
        situacao_beneficio string,
        valor_parcela string
    )
    partitioned by (
        ano string,
        mes string
    )
    stored as parquet
    location 's3://observatorio-nacional-fs/raw/social/portal_transparencia/parquet/peti/'
    tblproperties (
    'projection.enabled' = 'true',
    'projection.ano.type' = 'integer',
    'projection.ano.range' = '2020,2035',
    'projection.mes.type' = 'integer',
    'projection.mes.range' = '1,12',
    'projection.mes.digits' = '2',
    'storage.location.template' = 's3://observatorio-nacional-fs/raw/social/portal_transparencia/parquet/peti/ano=${ano}/mes=${mes}/'
    )
    {% endcall %}
    {% call statement('repair_raw_pt_peti') %}
        msck repair table social.raw_pt_peti;
    {% endcall %}

    {% call statement('drop_raw_pt_seguro_defeso') %}
        drop table if exists social.raw_pt_seguro_defeso;
    {% endcall %}

    {% call statement('create_raw_pt_seguro_defeso') %}
    create external table if not exists social.raw_pt_seguro_defeso (
        mes_referencia string,
        uf string,
        codigo_municipio_siafi string,
        nome_municipio string,
        cpf_favorecido string,
        nis_favorecido string,
        rgp_favorecido string,
        nome_favorecido string,
        valor_parcela string
    )
    partitioned by (
        ano string,
        mes string
    )
    stored as parquet
    location 's3://observatorio-nacional-fs/raw/social/portal_transparencia/parquet/seguro-defeso/'
    tblproperties (
    'projection.enabled' = 'true',
    'projection.ano.type' = 'integer',
    'projection.ano.range' = '2020,2035',
    'projection.mes.type' = 'integer',
    'projection.mes.range' = '1,12',
    'projection.mes.digits' = '2',
    'storage.location.template' = 's3://observatorio-nacional-fs/raw/social/portal_transparencia/parquet/seguro-defeso/ano=${ano}/mes=${mes}/'
    )
    {% endcall %}
    {% call statement('repair_raw_pt_seguro_defeso') %}
        msck repair table social.raw_pt_seguro_defeso;
    {% endcall %}


    {% call statement('drop_raw_raw_pt_bpc') %}
        drop table if exists social.raw_pt_bpc;
    {% endcall %}

    {% call statement('create_raw_pt_bpc') %}
        create external table if not exists social.raw_pt_bpc (
            mes_competencia string,
            mes_referencia string,
            uf string,
            codigo_municipio_siafi string,
            nome_municipio string,
            cpf_beneficiario string,
            nis_beneficiario string,
            nome_beneficiario string,
            valor_parcela string
        )
        partitioned by (
            ano string,
            mes string
        )
        stored as parquet
        location 's3://observatorio-nacional-fs/raw/social/portal_transparencia/parquet/bpc/'
        tblproperties (
            'projection.enabled' = 'true',
            'projection.ano.type' = 'integer',
            'projection.ano.range' = '2020,2035',
            'projection.mes.type' = 'integer',
            'projection.mes.range' = '1,12',
            'projection.mes.digits' = '2',
            'storage.location.template' = 's3://observatorio-nacional-fs/raw/social/portal_transparencia/parquet/bpc/ano=${ano}/mes=${mes}/'
        )
    {% endcall %}

    {% call statement('repair_raw_pt_bpc') %}
        msck repair table social.raw_pt_bpc;
    {% endcall %}



    {% call statement('drop_raw_pt_pe_de_meia') %}
        drop table if exists social.raw_pt_pe_de_meia;
    {% endcall %}

    {% call statement('raw_pt_pe_de_meia') %}
        create external table if not exists social.raw_pt_pe_de_meia (
            mes_folha string,
            mes_referencia string,
            uf string,
            codigo_municipio_siafi string,
            nome_municipio string,
            cpf_beneficiario string,
            nis_beneficiario string,
            nis_responsavel string,
            etapa_ensino string,
            nome_beneficiario string,
            valor_parcela string
        )
        partitioned by (
            ano string,
            mes string
        )
        stored as parquet
        location 's3://observatorio-nacional-fs/raw/social/portal_transparencia/parquet/pe-de-meia/'
        tblproperties (
            'projection.enabled' = 'true',
            'projection.ano.type' = 'integer',
            'projection.ano.range' = '2020,2035',
            'projection.mes.type' = 'integer',
            'projection.mes.range' = '1,12',
            'projection.mes.digits' = '2',
            'storage.location.template' = 's3://observatorio-nacional-fs/raw/social/portal_transparencia/parquet/pe-de-meia/ano=${ano}/mes=${mes}/'
        )
    {% endcall %}

    {% call statement('repair_raw_pt_pe_de_meia') %}
        msck repair table social.raw_pt_pe_de_meia;
    {% endcall %}



    {% call statement('drop_raw_pt_seguro_defeso') %}
        drop table if exists social.raw_pt_seguro_defeso;
    {% endcall %}

    {% call statement('create_raw_pt_seguro_defeso') %}
        create external table if not exists social.raw_pt_seguro_defeso (
            ano_mes_referencia string,
            uf string,
            codigo_siafi_municipio string,
            nome_municipio string,
            cpf_favorecido string,
            nis_favorecido string,
            rgp_favorecido string,
            nome_favorecido string,
            valor_parcela string
        )
        partitioned by (
            ano string,
            mes string
        )
        stored as parquet
        location 's3://observatorio-nacional-fs/raw/social/portal_transparencia/parquet/seguro-defeso/'
        tblproperties (
            'projection.enabled' = 'true',
            'projection.ano.type' = 'integer',
            'projection.ano.range' = '2020,2035',
            'projection.mes.type' = 'integer',
            'projection.mes.range' = '1,12',
            'projection.mes.digits' = '2',
            'storage.location.template' = 's3://observatorio-nacional-fs/raw/social/portal_transparencia/parquet/seguro-defeso/ano=${ano}/mes=${mes}/'
        )
    {% endcall %}

    {% call statement('repair_raw_pt_seguro_defeso') %}
        msck repair table social.raw_pt_seguro_defeso;
    {% endcall %}


    {% call statement('drop_raw_pt_auxilio_emergencial') %}
        drop table if exists social.raw_pt_auxilio_emergencial;
    {% endcall %}

    {% call statement('create_raw_pt_auxilio_emergencial') %}
        create external table if not exists social.raw_pt_auxilio_emergencial (
            mes_disponibilizacao string,
            uf string,
            codigo_municipio_ibge string,
            nome_municipio string,
            cpf_beneficiario string,
            nis_beneficiario string,
            cpf_responsavel string,
            enquadramento string,
            nome_beneficiario string,
            parcela string,
            valor_beneficio string
        )
        partitioned by (
            ano string,
            mes string
        )
        stored as parquet
        location 's3://observatorio-nacional-fs/raw/social/portal_transparencia/parquet/auxilio-emergencial/'
        tblproperties (
            'projection.enabled' = 'true',
            'projection.ano.type' = 'integer',
            'projection.ano.range' = '2020,2035',
            'projection.mes.type' = 'integer',
            'projection.mes.range' = '1,12',
            'projection.mes.digits' = '2',
            'storage.location.template' = 's3://observatorio-nacional-fs/raw/social/portal_transparencia/parquet/auxilio-emergencial/ano=${ano}/mes=${mes}/'
        )
    {% endcall %}

    {% call statement('repair_raw_pt_auxilio_emergencial') %}
        msck repair table social.raw_pt_auxilio_emergencial;
    {% endcall %}


    {% call statement('drop_raw_pt_auxilio_reconstrucao') %}
        drop table if exists social.raw_pt_auxilio_reconstrucao;
    {% endcall %}

    {% call statement('create_raw_pt_auxilio_reconstrucao') %}
        create external table if not exists social.raw_pt_auxilio_reconstrucao (
            data_efetivacao_parcela string,
            uf string,
            nome_municipio string,
            cpf_favorecido string,
            nome_favorecido string,
            valor_parcela string
        )
        partitioned by (
            ano string,
            mes string
        )
        stored as parquet
        location 's3://observatorio-nacional-fs/raw/social/portal_transparencia/parquet/auxilio-reconstrucao/'
        tblproperties (
            'projection.enabled' = 'true',
            'projection.ano.type' = 'integer',
            'projection.ano.range' = '2020,2035',
            'projection.mes.type' = 'integer',
            'projection.mes.range' = '1,12',
            'projection.mes.digits' = '2',
            'storage.location.template' = 's3://observatorio-nacional-fs/raw/social/portal_transparencia/parquet/auxilio-reconstrucao/ano=${ano}/mes=${mes}/'
        )
    {% endcall %}

    {% call statement('repair_raw_pt_auxilio_reconstrucao') %}
        msck repair table social.raw_pt_auxilio_reconstrucao;
    {% endcall %}

{% endmacro %}