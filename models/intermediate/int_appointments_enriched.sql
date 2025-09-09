{{
  config(
    materialized='view',
    tags=['intermediate']
  )
}}

-- Intermediate model that enriches appointments with patient and doctor context
-- 
-- This model joins cleaned appointment data with patient and doctor information
-- to create a comprehensive view for appointment analytics. It serves as the
-- foundation for appointment-related business intelligence and reporting.
--
-- Data sources:
-- - stg_appointments: Core appointment data with timing categorizations
-- - stg_patients: Patient demographics and age groupings  
-- - stg_doctors: Doctor information with normalized specialties
--
-- Business value:
-- - Enables patient-doctor appointment pattern analysis
-- - Supports specialty-based appointment volume reporting
-- - Facilitates demographic analysis of healthcare utilization
-- - Provides foundation for appointment scheduling optimization
--
-- Usage examples:
-- - Appointment volume by doctor specialty
-- - Patient age group utilization patterns
-- - Weekend vs weekday appointment preferences
-- - Seasonal appointment trends by patient demographics

SELECT 
    a.appointment_id,
    a.appointment_date,
    a.appointment_reason,
    a.appointment_status,
    a.appointment_timing,
    a.appointment_year,
    a.appointment_month,
    a.day_of_week,
    a.weekend_indicator,
    
    -- Patient information
    p.patient_id,
    p.patient_name,
    p.age,
    p.age_group,
    p.gender,
    
    -- Doctor information  
    d.doctor_id,
    d.doctor_name,
    d.specialty,
    d.normalized_specialty,
    
    a.created_at,
    a.updated_at
    
FROM {{ ref('stg_appointments') }} a
LEFT JOIN {{ ref('stg_patients') }} p 
    ON a.patient_id = p.patient_id
LEFT JOIN {{ ref('stg_doctors') }} d 
    ON a.doctor_id = d.doctor_id
