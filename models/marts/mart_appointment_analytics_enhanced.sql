{{ config(
    materialized='table',
    tags=['marts', 'appointments', 'analytics'],
    alias='appointments'  # ← Simple table name
) }}

-- Enhanced Appointments Table
-- Simple name for application integration

SELECT
    -- Basic appointment information
    aa.id,
    aa.appointment_date,
    aa.appointment_year,
    aa.appointment_month,
    aa.appointment_day,
    aa.appointment_status,
    aa.urgency_level,
    aa.reason,

    -- Patient and doctor information
    aa.patient_name,
    aa.patient_age_group,
    aa.patient_gender,
    aa.doctor_name,
    aa.doctor_specialty,

    -- Scheduling analytics
    aa.season,
    aa.day_of_week,
    aa.is_weekend,
    aa.appointment_age_days,
    aa.seasonal_pattern,

    -- Workload and efficiency
    aa.doctor_daily_appointments,
    aa.doctor_weekly_appointments,
    aa.doctor_workload_category,
    aa.scheduling_efficiency,

    -- Patient behavior
    aa.patient_visit_number,
    aa.patient_loyalty_tier,

    -- Business insights
    aa.demand_indicator,

    -- Appointment insights
    CASE
        WHEN aa.appointment_status = 'Completed' AND aa.urgency_level = 'Emergency' THEN '✅ Emergency handled successfully'
        WHEN aa.appointment_status = 'Scheduled' AND aa.appointment_date < CURRENT_DATE() + INTERVAL 1 DAY THEN '⏰ Urgent scheduling needed'
        WHEN aa.doctor_workload_category = 'Overbooked' THEN '⚠️ Doctor overbooked - consider redistribution'
        WHEN aa.is_weekend = true AND aa.urgency_level != 'Emergency' THEN '📅 Weekend non-emergency - optimize scheduling'
        ELSE '📊 Standard appointment'
    END as appointment_insight,

    -- Operational recommendations
    CASE
        WHEN aa.doctor_workload_category = 'Overbooked' THEN 'Consider adding more doctors or redistributing appointments'
        WHEN aa.scheduling_efficiency = 'After Hours' THEN 'Review after-hours scheduling policies'
        WHEN aa.demand_indicator = 'High Demand' THEN 'Consider increasing capacity for high-demand periods'
        WHEN aa.patient_loyalty_tier = 'First Time' THEN 'Focus on patient experience for retention'
        ELSE 'Operations running smoothly'
    END as operational_recommendation,

    -- Seasonal insights
    CASE
        WHEN aa.seasonal_pattern = 'Winter Peak' THEN 'Cold season - expect higher respiratory cases'
        WHEN aa.seasonal_pattern = 'Summer Slow' THEN 'Summer slowdown - opportunity for maintenance'
        ELSE 'Regular seasonal patterns'
    END as seasonal_insight,

    -- Data freshness
    aa.intermediate_loaded_at,
    CURRENT_TIMESTAMP() as mart_created_at

FROM {{ ref('int_appointment_analytics') }} aa

ORDER BY aa.appointment_date DESC, aa.urgency_level