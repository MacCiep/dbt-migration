{{ config(
    materialized='view',
    tags=['staging', 'enhanced']
) }}

-- Enhanced staging model for patients with comprehensive health metrics
-- This model reads from the source patients table and adds calculated fields

WITH patient_metrics AS (
    SELECT
        p.id,
        p.name,
        p.date_of_birth,
        p.gender,
        -- Age calculation
        EXTRACT(YEAR FROM CURRENT_DATE()) - EXTRACT(YEAR FROM p.date_of_birth) as age,

        -- Visit metrics
        COUNT(a.id) as total_appointments,
        COUNT(DISTINCT a.doctor_id) as unique_doctors_seen,
        MIN(a.appointment_date) as first_visit_date,
        MAX(a.appointment_date) as last_visit_date,

        -- Prescription metrics
        COUNT(pr.id) as total_prescriptions,
        COUNT(DISTINCT pr.medication) as unique_medications,

        -- Days since last visit
        CASE
            WHEN MAX(a.appointment_date) IS NOT NULL
            THEN DATE_DIFF(CURRENT_DATE(), MAX(a.appointment_date), DAY)
            ELSE NULL
        END as days_since_last_visit

    FROM {{ source('healthcare_source', 'patients') }} p
    LEFT JOIN {{ source('healthcare_source', 'appointments') }} a ON p.id = a.patient_id
    LEFT JOIN {{ source('healthcare_source', 'prescriptions') }} pr ON a.id = pr.appointment_id
    GROUP BY p.id, p.name, p.date_of_birth, p.gender
)

SELECT
    pm.*,

    -- Age group classification
    CASE
        WHEN pm.age < 18 THEN 'Minor'
        WHEN pm.age < 65 THEN 'Adult'
        ELSE 'Senior'
    END as age_group,

    -- Appointment frequency classification
    CASE
        WHEN pm.total_appointments >= 10 THEN 'Frequent'
        WHEN pm.total_appointments >= 5 THEN 'Regular'
        WHEN pm.total_appointments >= 2 THEN 'Occasional'
        ELSE 'New'
    END as appointment_frequency,

    -- Loyalty status based on recency and frequency
    CASE
        WHEN pm.days_since_last_visit <= 30 THEN 'Active'
        WHEN pm.days_since_last_visit <= 90 THEN 'Regular'
        WHEN pm.days_since_last_visit <= 180 THEN 'Occasional'
        ELSE 'Inactive'
    END as loyalty_status,

    -- Health risk level based on healthcare utilization
    CASE
        WHEN pm.total_appointments >= 15 OR pm.total_prescriptions >= 20 THEN 'High'
        WHEN pm.total_appointments >= 8 OR pm.total_prescriptions >= 10 THEN 'Medium'
        WHEN pm.total_appointments >= 3 OR pm.total_prescriptions >= 5 THEN 'Low'
        ELSE 'Minimal'
    END as health_risk_level,

    -- Healthcare engagement score (0-100)
    CASE
        WHEN pm.total_appointments >= 20 THEN 100
        WHEN pm.total_appointments >= 10 THEN 80
        WHEN pm.total_appointments >= 5 THEN 60
        WHEN pm.total_appointments >= 2 THEN 40
        WHEN pm.total_appointments >= 1 THEN 20
        ELSE 0
    END as engagement_score,

    -- Load timestamp
    CURRENT_TIMESTAMP() as loaded_at

FROM patient_metrics pm