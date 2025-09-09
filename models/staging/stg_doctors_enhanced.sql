{{ config(
    materialized='view',
    tags=['staging', 'enhanced']
) }}

-- Enhanced staging model for doctors with additional derived columns
-- This model reads from the source doctors table and adds calculated fields

WITH doctor_metrics AS (
    SELECT
        d.id,
        d.name,
        d.specialty,
        -- Calculate experience metrics
        COUNT(DISTINCT a.patient_id) as total_patients_served,
        COUNT(a.id) as total_appointments,
        MIN(a.appointment_date) as first_appointment_date,
        MAX(a.appointment_date) as last_appointment_date,
        -- Calculate completion rate
        ROUND(
            (COUNT(CASE WHEN a.appointment_date < CURRENT_DATE() THEN 1 END) * 100.0) /
            NULLIF(COUNT(a.id), 0), 2
        ) as completion_rate_pct
    FROM {{ source('healthcare_source', 'doctors') }} d
    LEFT JOIN {{ source('healthcare_source', 'appointments') }} a ON d.id = a.doctor_id
    GROUP BY d.id, d.name, d.specialty
)

SELECT
    dm.*,
    -- Experience level based on patient count
    CASE
        WHEN dm.total_patients_served > 50 THEN 'Expert'
        WHEN dm.total_patients_served > 25 THEN 'Advanced'
        WHEN dm.total_patients_served > 10 THEN 'Experienced'
        WHEN dm.total_patients_served > 5 THEN 'Intermediate'
        ELSE 'Junior'
    END as experience_level,

    -- Specialization rank based on appointment volume
    CASE
        WHEN dm.total_appointments > 50 THEN 1  -- Expert
        WHEN dm.total_appointments > 25 THEN 2  -- Advanced
        WHEN dm.total_appointments > 10 THEN 3  -- Intermediate
        ELSE 4  -- Junior
    END as specialization_rank,

    -- Years active calculation
    CASE
        WHEN dm.first_appointment_date IS NOT NULL
        THEN EXTRACT(YEAR FROM CURRENT_DATE()) - EXTRACT(YEAR FROM dm.first_appointment_date)
        ELSE 0
    END as years_active,

    -- Performance tier
    CASE
        WHEN dm.completion_rate_pct >= 90 THEN 'High Performer'
        WHEN dm.completion_rate_pct >= 75 THEN 'Good Performer'
        WHEN dm.completion_rate_pct >= 60 THEN 'Average Performer'
        ELSE 'Needs Improvement'
    END as performance_tier,

    -- Load timestamp
    CURRENT_TIMESTAMP() as loaded_at

FROM doctor_metrics dm