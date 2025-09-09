{{ config(
    materialized='view',
    tags=['staging', 'enhanced']
) }}

-- Enhanced staging model for appointments with comprehensive scheduling analytics
-- This model reads from the source appointments table and adds calculated fields

WITH appointment_enhanced AS (
    SELECT
        a.id,
        a.patient_id,
        a.doctor_id,
        a.appointment_date,
        a.reason,

        -- Patient information
        p.name as patient_name,
        p.gender as patient_gender,
        EXTRACT(YEAR FROM CURRENT_DATE()) - EXTRACT(YEAR FROM p.date_of_birth) as patient_age,

        -- Doctor information
        d.name as doctor_name,
        d.specialty as doctor_specialty,

        -- Prescription count for this appointment
        COUNT(pr.id) as prescription_count,

        -- Load timestamp
        CURRENT_TIMESTAMP() as loaded_at

    FROM {{ source('healthcare_source', 'appointments') }} a
    LEFT JOIN {{ source('healthcare_source', 'patients') }} p ON a.patient_id = p.id
    LEFT JOIN {{ source('healthcare_source', 'doctors') }} d ON a.doctor_id = d.id
    LEFT JOIN {{ source('healthcare_source', 'prescriptions') }} pr ON a.id = pr.appointment_id
    GROUP BY a.id, a.patient_id, a.doctor_id, a.appointment_date, a.reason,
             p.name, p.gender, p.date_of_birth, d.name, d.specialty
)

SELECT
    ae.*,

    -- Appointment status
    CASE
        WHEN ae.appointment_date < CURRENT_DATE() THEN 'Completed'
        WHEN ae.appointment_date = CURRENT_DATE() THEN 'Today'
        ELSE 'Scheduled'
    END as appointment_status,

    -- Urgency level based on reason
    CASE
        WHEN LOWER(ae.reason) LIKE '%emergency%' THEN 'Emergency'
        WHEN LOWER(ae.reason) LIKE '%urgent%' THEN 'Urgent'
        WHEN LOWER(ae.reason) LIKE '%follow-up%' THEN 'Follow-up'
        WHEN LOWER(ae.reason) LIKE '%check%' THEN 'Routine'
        WHEN LOWER(ae.reason) LIKE '%consultation%' THEN 'Consultation'
        ELSE 'Standard'
    END as urgency_level,

    -- Seasonal analysis
    CASE
        WHEN EXTRACT(MONTH FROM ae.appointment_date) IN (12, 1, 2) THEN 'Winter'
        WHEN EXTRACT(MONTH FROM ae.appointment_date) IN (3, 4, 5) THEN 'Spring'
        WHEN EXTRACT(MONTH FROM ae.appointment_date) IN (6, 7, 8) THEN 'Summer'
        ELSE 'Fall'
    END as season,

    -- Day of week
    FORMAT_DATE('%A', ae.appointment_date) as day_of_week,

    -- Weekend indicator
    CASE
        WHEN EXTRACT(DAYOFWEEK FROM ae.appointment_date) IN (1, 7) THEN true
        ELSE false
    END as is_weekend,

    -- Appointment age in days
    DATE_DIFF(CURRENT_DATE(), ae.appointment_date, DAY) as appointment_age_days,

    -- Patient age group
    CASE
        WHEN ae.patient_age < 18 THEN 'Minor'
        WHEN ae.patient_age < 65 THEN 'Adult'
        ELSE 'Senior'
    END as patient_age_group,

    -- Time-based categorization
    CASE
        WHEN ae.appointment_date < CURRENT_DATE() - INTERVAL 365 DAY THEN 'Historical'
        WHEN ae.appointment_date < CURRENT_DATE() - INTERVAL 90 DAY THEN 'Old'
        WHEN ae.appointment_date < CURRENT_DATE() - INTERVAL 30 DAY THEN 'Recent'
        WHEN ae.appointment_date <= CURRENT_DATE() THEN 'Current'
        ELSE 'Future'
    END as time_category

FROM appointment_enhanced ae