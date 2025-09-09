{{ config(
    materialized='view',
    tags=['intermediate', 'metrics']
) }}

-- Intermediate model for patient health and engagement metrics
-- Provides reusable calculations for patient analytics

WITH patient_health_metrics AS (
    SELECT
        p.*,
        -- Health utilization patterns
        ROUND(p.total_appointments * 1.0 / NULLIF(p.age, 0), 2) as appointments_per_year_of_life,
        ROUND(p.total_prescriptions * 1.0 / NULLIF(p.total_appointments, 0), 2) as prescriptions_per_appointment,

        -- Healthcare engagement score components
        CASE WHEN p.days_since_last_visit <= 30 THEN 100
             WHEN p.days_since_last_visit <= 90 THEN 75
             WHEN p.days_since_last_visit <= 180 THEN 50
             WHEN p.days_since_last_visit <= 365 THEN 25
             ELSE 0 END as recency_score,

        CASE WHEN p.total_appointments >= 20 THEN 100
             WHEN p.total_appointments >= 10 THEN 80
             WHEN p.total_appointments >= 5 THEN 60
             WHEN p.total_appointments >= 2 THEN 40
             WHEN p.total_appointments >= 1 THEN 20
             ELSE 0 END as frequency_score,

        -- Risk stratification
        CASE
            WHEN p.total_appointments >= 15 AND p.total_prescriptions >= 20 THEN 'Very High Risk'
            WHEN p.total_appointments >= 10 AND p.total_prescriptions >= 15 THEN 'High Risk'
            WHEN p.total_appointments >= 5 AND p.total_prescriptions >= 10 THEN 'Medium Risk'
            WHEN p.total_appointments >= 2 AND p.total_prescriptions >= 5 THEN 'Low Risk'
            ELSE 'Minimal Risk'
        END as risk_stratification

    FROM {{ ref('stg_patients_enhanced') }} p
)

SELECT
    phm.*,
    -- Combined engagement score
    ROUND((phm.recency_score + phm.frequency_score) / 2, 1) as combined_engagement_score,

    -- Patient segment based on multiple factors
    CASE
        WHEN phm.age_group = 'Senior' AND phm.health_risk_level = 'High' THEN 'High-Need Senior'
        WHEN phm.age_group = 'Minor' AND phm.appointment_frequency = 'Frequent' THEN 'Frequent Pediatric'
        WHEN phm.loyalty_status = 'Active' AND phm.engagement_score >= 80 THEN 'Loyal High-Engagement'
        WHEN phm.loyalty_status = 'Inactive' AND phm.days_since_last_visit > 365 THEN 'At-Risk Inactive'
        ELSE 'Standard Patient'
    END as patient_segment,

    -- Healthcare cost prediction category
    CASE
        WHEN phm.risk_stratification = 'Very High Risk' THEN 'Very High Cost'
        WHEN phm.risk_stratification = 'High Risk' THEN 'High Cost'
        WHEN phm.risk_stratification = 'Medium Risk' THEN 'Medium Cost'
        WHEN phm.risk_stratification = 'Low Risk' THEN 'Low Cost'
        ELSE 'Minimal Cost'
    END as predicted_cost_category,

    -- Load timestamp for this intermediate layer
    CURRENT_TIMESTAMP() as intermediate_loaded_at

FROM patient_health_metrics phm