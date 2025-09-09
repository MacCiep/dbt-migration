{{ config(
    materialized='table',
    tags=['marts', 'doctors', 'analytics'],
    alias='doctors'  # ← Simple table name
) }}

-- Enhanced Doctors Table
-- Simple name for application integration

SELECT
    -- Basic doctor information
    dp.id,
    dp.name,
    dp.specialty,
    dp.experience_level,
    dp.specialization_rank,
    dp.years_active,
    dp.performance_category,
    dp.performance_percentile,

    -- Patient and appointment metrics
    dp.total_patients_served,
    dp.total_appointments,
    dp.avg_appointments_per_year,
    dp.avg_patients_per_appointment,
    dp.completion_rate_pct,

    -- Specialty ranking
    dp.specialty_rank,

    -- Performance insights
    CASE
        WHEN dp.performance_percentile >= 90 THEN '⭐ Top 10% Performer'
        WHEN dp.performance_percentile >= 75 THEN '✅ High Performer'
        WHEN dp.performance_percentile >= 50 THEN '📊 Average Performer'
        WHEN dp.performance_percentile >= 25 THEN '⚠️ Below Average'
        ELSE '🚨 Needs Attention'
    END as performance_insight,

    -- Business recommendations
    CASE
        WHEN dp.completion_rate_pct < 70 THEN 'Consider appointment optimization training'
        WHEN dp.specialty_rank > 3 THEN 'May benefit from additional support'
        WHEN dp.years_active < 2 THEN 'New doctor - monitor closely'
        ELSE 'Performing well - maintain current practices'
    END as business_recommendation,

    -- Data freshness
    dp.intermediate_loaded_at,
    CURRENT_TIMESTAMP() as mart_created_at

FROM {{ ref('int_doctor_performance') }} dp

ORDER BY dp.performance_percentile DESC, dp.total_appointments DESC