-- Example of how to modify your staging model to use Airbyte data
-- You can switch between seed data and Airbyte data by changing the source

{{
  config(
    materialized='view',
    tags=['staging', 'source']
  )
}}

-- Choose your data source:
-- Option 1: Use current seed data (what you have now)
-- Option 2: Use Airbyte raw data (when you set up sources)

{% set use_airbyte_data = var('use_airbyte_data', false) %}

{% if use_airbyte_data %}
    -- Use Airbyte raw data
    SELECT 
        patient_id,
        TRIM(patient_name) as patient_name,
        date_of_birth,
        LOWER(TRIM(gender)) as gender,
        DATE_PART('year', AGE(date_of_birth)) as age,
        CASE 
            WHEN DATE_PART('year', AGE(date_of_birth)) < 18 THEN 'Minor'
            WHEN DATE_PART('year', AGE(date_of_birth)) BETWEEN 18 AND 64 THEN 'Adult' 
            ELSE 'Senior'
        END as age_group,
        CURRENT_TIMESTAMP as created_at,
        CURRENT_TIMESTAMP as updated_at
    FROM {{ ref('raw_patients') }}
    WHERE patient_name IS NOT NULL
      AND date_of_birth IS NOT NULL
      AND gender IS NOT NULL
{% else %}
    -- Use current seed data (default)
    SELECT 
        id as patient_id,
        TRIM(name) as patient_name,
        date_of_birth,
        LOWER(TRIM(gender)) as gender,
        DATE_PART('year', AGE(date_of_birth)) as age,
        CASE 
            WHEN DATE_PART('year', AGE(date_of_birth)) < 18 THEN 'Minor'
            WHEN DATE_PART('year', AGE(date_of_birth)) BETWEEN 18 AND 64 THEN 'Adult' 
            ELSE 'Senior'
        END as age_group,
        CURRENT_TIMESTAMP as created_at,
        CURRENT_TIMESTAMP as updated_at
    FROM {{ source('healthcare', 'patients') }}
    WHERE name IS NOT NULL
      AND date_of_birth IS NOT NULL
      AND gender IS NOT NULL
{% endif %}
