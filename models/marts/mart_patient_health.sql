{{ config(
    materialized='table',
    tags=['marts', 'patients', 'analytics'],
    alias='patients'  # ← Simple table name
) }}

-- Enhanced Patients Table
-- Simple name for application integration

SELECT
    -- Basic patient information
    phm.id,
    phm.name,
    phm.age,
    phm.age_group,
    phm.gender,
    phm.date_of_birth,

    -- Health metrics
    phm.total_appointments,
    phm.total_prescriptions,
    phm.unique_medications,
    phm.appointments_per_year_of_life,
    phm.prescriptions_per_appointment,

    -- Engagement and loyalty
    phm.appointment_frequency,
    phm.loyalty_status,
    phm.engagement_score,
    phm.combined_engagement_score,
    phm.days_since_last_visit,

    -- Risk and segmentation
    phm.health_risk_level,
    phm.risk_stratification,
    phm.patient_segment,
    phm.predicted_cost_category,

    -- Healthcare utilization insights
    CASE
        WHEN phm.combined_engagement_score >= 80 THEN '🏆 Highly Engaged'
        WHEN phm.combined_engagement_score >= 60 THEN '✅ Well Engaged'
        WHEN phm.combined_engagement_score >= 40 THEN '📊 Moderately Engaged'
        WHEN phm.combined_engagement_score >= 20 THEN '⚠️ Low Engagement'
        ELSE '🚨 At Risk'
    END as engagement_insight,

    -- Patient care recommendations
    CASE
        WHEN phm.health_risk_level = 'High' AND phm.days_since_last_visit > 90 THEN 'Immediate follow-up recommended'
        WHEN phm.patient_segment = 'At-Risk Inactive' THEN 'Re-engagement campaign needed'
        WHEN phm.risk_stratification = 'Very High Risk' THEN 'Care coordination required'
        WHEN phm.loyalty_status = 'Active' THEN 'Maintain current care relationship'
        ELSE 'Standard care monitoring'
    END as care_recommendation,

    -- Preventive care opportunities
    CASE
        WHEN phm.age_group = 'Senior' AND phm.total_appointments < 2 THEN 'Senior wellness check recommended'
        WHEN phm.age_group = 'Minor' AND phm.total_appointments < 1 THEN 'Pediatric wellness visit needed'
        WHEN phm.health_risk_level = 'High' AND phm.days_since_last_visit > 180 THEN 'Chronic care management needed'
        ELSE 'Regular preventive care schedule'
    END as preventive_care_opportunity,

    -- Data freshness
    phm.intermediate_loaded_at,
    CURRENT_TIMESTAMP() as mart_created_at

FROM {{ ref('int_patient_health_metrics') }} phm

ORDER BY phm.combined_engagement_score DESC, phm.health_risk_level