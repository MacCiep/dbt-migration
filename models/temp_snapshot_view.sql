-- Temporary model to view snapshot structure
{{ config(materialized='table') }}

SELECT 
    id,
    patient_id,
    doctor_id,
    appointment_date,
    reason,
    snapshot_timestamp,
    dbt_scd_id,
    dbt_updated_at,
    dbt_valid_from,
    dbt_valid_to
FROM {{ ref('appointments_snapshot') }}
LIMIT 5
