{{ config(
    materialized='table',
    tags=['marts', 'prescriptions', 'analytics'],
    alias='prescriptions'  # ← Simple table name
) }}

-- Enhanced Prescriptions Table
-- Simple name for application integration

SELECT
    -- Basic prescription information
    pa.id,
    pa.appointment_id,
    pa.medication,
    pa.dosage,
    pa.instructions,
    pa.appointment_date,

    -- Patient and doctor information
    pa.patient_name,
    pa.patient_age_group,
    pa.patient_gender,
    pa.doctor_name,
    pa.doctor_specialty,

    -- Medication analytics
    pa.medication_category,
    pa.dosage_complexity,
    pa.medication_strength,
    pa.prescription_status,
    pa.is_controlled_substance,

    -- Usage patterns
    pa.patient_category_prescription_count,
    pa.doctor_medication_frequency,
    pa.patient_unique_medications,
    pa.prescription_age_days,

    -- Risk and adherence
    pa.medication_adherence_status,
    pa.medication_risk_category,
    pa.medication_regimen_complexity,

    -- Business insights
    CASE
        WHEN pa.is_controlled_substance = true THEN '🔴 Controlled substance - monitor closely'
        WHEN pa.medication_adherence_status = 'Currently Active' THEN '✅ Active medication management'
        WHEN pa.prescription_status = 'Expired' THEN '⚠️ Prescription may need renewal'
        WHEN pa.dosage_complexity = 'Complex' THEN '📋 Complex regimen - patient education needed'
        ELSE '📊 Standard prescription'
    END as prescription_insight,

    -- Clinical recommendations
    CASE
        WHEN pa.medication_regimen_complexity = 'Polypharmacy' THEN 'Consider medication review and consolidation'
        WHEN pa.is_controlled_substance = true AND pa.patient_age_group = 'Senior' THEN 'Enhanced monitoring for controlled substances in seniors'
        WHEN pa.medication_category = 'Mental Health' AND pa.prescription_age_days > 90 THEN 'Mental health follow-up recommended'
        WHEN pa.dosage_complexity = 'Complex' THEN 'Patient counseling on medication regimen advised'
        ELSE 'Standard medication management'
    END as clinical_recommendation,

    -- Pharmacy operations insights
    CASE
        WHEN pa.doctor_medication_frequency >= 10 THEN 'High-volume medication - ensure adequate stock'
        WHEN pa.medication_category = 'Antibiotic' THEN 'Antibiotic stewardship monitoring required'
        WHEN pa.prescription_status = 'Current' AND pa.prescription_age_days <= 7 THEN 'New prescription - prioritize filling'
        ELSE 'Standard pharmacy operations'
    END as pharmacy_operations_insight,

    -- Cost management insights
    pa.cost_implication_category,

    CASE
        WHEN pa.cost_implication_category = 'High Cost Category' THEN 'High-cost medication - utilization review recommended'
        WHEN pa.medication_category = 'Supplement' THEN 'Consider cost-effective alternatives'
        WHEN pa.patient_unique_medications >= 5 THEN 'Polypharmacy - cost optimization opportunity'
        ELSE 'Standard cost management'
    END as cost_management_recommendation,

    -- Data freshness
    pa.intermediate_loaded_at,
    CURRENT_TIMESTAMP() as mart_created_at

FROM {{ ref('int_prescription_analytics') }} pa

ORDER BY pa.appointment_date DESC, pa.medication_category