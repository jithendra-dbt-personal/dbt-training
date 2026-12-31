{% snapshot snap_customers %}

{{
    config(
        target_schema='SNAPSHOTS',
        unique_key='CUSTOMER_ID',
        strategy='check',
        check_cols='all'
    )
}}

SELECT *
FROM {{ source('retail_raw', 'raw_customers') }}

{% endsnapshot %}