{{
  config(
    materialized='view',
    tags=['intermediate']
  )
}}

-- Intermediate model that enriches prescriptions with full appointment context
--
-- This model combines prescription data with complete appointment, patient, and doctor
-- information to enable comprehensive medication analytics and prescribing pattern analysis.
-- It provides the richest dataset for understanding medication usage across the healthcare system.
--
-- Data sources:
-- - stg_prescriptions: Clean prescription data with medication categorization
-- - int_appointments_enriched: Full appointment context with patient/doctor details
--
-- Business value:
-- - Enables medication usage analysis by patient demographics
-- - Supports prescribing pattern analysis by doctor specialty
-- - Facilitates drug utilization studies and pharmacy management
-- - Provides foundation for medication adherence and safety monitoring
-- - Enables cost analysis and formulary optimization
--
-- Analytics capabilities:
-- - Prescription volume by therapeutic category
-- - Prescribing patterns by doctor specialty and patient age group
-- - Medication usage trends over time
-- - Drug interaction and safety analysis potential
-- - Pharmacy inventory and cost management insights
--
-- Key relationships:
-- - Each prescription links to exactly one appointment
-- - Appointments connect prescriptions to patient-doctor encounters
-- - Enables tracking of medication changes across multiple visits

SELECT 
    pr.prescription_id,
    pr.medication_name,
    pr.dosage,
    pr.instructions,
    pr.medication_category,
    pr.dosing_frequency,
    pr.prescribed_date,
    
    -- Appointment information
    a.appointment_id,
    a.appointment_date,
    a.appointment_reason,
    a.appointment_status,
    
    -- Patient information
    a.patient_id,
    a.patient_name,
    a.age,
    a.age_group,
    a.gender,
    
    -- Doctor information
    a.doctor_id,
    a.doctor_name,
    a.normalized_specialty,
    
    pr.created_at,
    pr.updated_at
    
FROM {{ ref('stg_prescriptions') }} pr
LEFT JOIN {{ ref('int_appointments_enriched') }} a 
    ON pr.appointment_id = a.appointment_id
