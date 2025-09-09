{{ config(
    materialized='view',
    tags=['intermediate', 'metrics']
) }}

-- Intermediate model for doctor performance metrics
-- Provides reusable calculations for doctor analytics

WITH doctor_performance AS (
    SELECT
        d.*,
        -- Additional calculated metrics
        ROUND(d.total_appointments * 1.0 / NULLIF(d.years_active, 0), 2) as avg_appointments_per_year,
        ROUND(d.total_patients_served * 1.0 / NULLIF(d.total_appointments, 0), 2) as avg_patients_per_appointment,

        -- Specialty performance ranking within specialty
        ROW_NUMBER() OVER (
            PARTITION BY d.specialty
            ORDER BY d.total_appointments DESC, d.completion_rate_pct DESC
        ) as specialty_rank,

        -- Overall performance percentile
        ROUND(
            PERCENT_RANK() OVER (ORDER BY d.total_appointments) * 100, 1
        ) as performance_percentile

    FROM {{ ref('stg_doctors_enhanced') }} d
)

SELECT
    dp.*,
    -- Performance category based on percentile
    CASE
        WHEN dp.performance_percentile >= 80 THEN 'Top Performer'
        WHEN dp.performance_percentile >= 60 THEN 'High Performer'
        WHEN dp.performance_percentile >= 40 THEN 'Average Performer'
        WHEN dp.performance_percentile >= 20 THEN 'Below Average'
        ELSE 'Needs Attention'
    END as performance_category,

    -- Load timestamp for this intermediate layer
    CURRENT_TIMESTAMP() as intermediate_loaded_at

FROM doctor_performance dp