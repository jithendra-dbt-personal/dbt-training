{% snapshot snap_products %}

{{
    config(
        target_schema='SNAPSHOTS',
        unique_key='PRODUCT_ID',
        strategy='check',
        check_cols=['UNIT_PRICE', 'UNIT_COST', 'CATEGORY']
    )
}}

SELECT *
FROM {{ source('retail_raw', 'raw_products') }}

{% endsnapshot %}