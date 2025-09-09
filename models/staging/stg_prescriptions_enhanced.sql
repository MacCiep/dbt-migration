{{ config(
    materialized='view',
    tags=['staging', 'enhanced']
) }}

-- Enhanced staging model for prescriptions with medication analytics
-- This model reads from the source prescriptions table and adds calculated fields

WITH prescription_enhanced AS (
    SELECT
        pr.id,
        pr.appointment_id,
        pr.medication,
        pr.dosage,
        pr.instructions,

        -- Appointment information
        a.appointment_date,
        a.patient_id,
        a.doctor_id,

        -- Patient information
        p.name as patient_name,
        p.gender as patient_gender,
        EXTRACT(YEAR FROM CURRENT_DATE()) - EXTRACT(YEAR FROM p.date_of_birth) as patient_age,

        -- Doctor information
        d.name as doctor_name,
        d.specialty as doctor_specialty,

        -- Load timestamp
        CURRENT_TIMESTAMP() as loaded_at

    FROM {{ source('healthcare_source', 'prescriptions') }} pr
    LEFT JOIN {{ source('healthcare_source', 'appointments') }} a ON pr.appointment_id = a.id
    LEFT JOIN {{ source('healthcare_source', 'patients') }} p ON a.patient_id = p.id
    LEFT JOIN {{ source('healthcare_source', 'doctors') }} d ON a.doctor_id = d.id
)

SELECT
    pe.*,

    -- Medication category classification
    CASE
        WHEN LOWER(pe.medication) LIKE '%pain%' OR LOWER(pe.medication) LIKE '%analgesic%' THEN 'Pain Relief'
        WHEN LOWER(pe.medication) LIKE '%antibiotic%' OR LOWER(pe.medication) LIKE '%infection%' THEN 'Antibiotic'
        WHEN LOWER(pe.medication) LIKE '%antidepressant%' OR LOWER(pe.medication) LIKE '%anxiety%' THEN 'Mental Health'
        WHEN LOWER(pe.medication) LIKE '%blood pressure%' OR LOWER(pe.medication) LIKE '%hypertension%' THEN 'Cardiovascular'
        WHEN LOWER(pe.medication) LIKE '%diabetes%' OR LOWER(pe.medication) LIKE '%insulin%' THEN 'Diabetes'
        WHEN LOWER(pe.medication) LIKE '%cholesterol%' OR LOWER(pe.medication) LIKE '%statin%' THEN 'Cholesterol'
        WHEN LOWER(pe.medication) LIKE '%vitamin%' OR LOWER(pe.medication) LIKE '%supplement%' THEN 'Supplement'
        WHEN LOWER(pe.medication) LIKE '%asthma%' OR LOWER(pe.medication) LIKE '%inhaler%' THEN 'Respiratory'
        WHEN LOWER(pe.medication) LIKE '%allergy%' OR LOWER(pe.medication) LIKE '%antihistamine%' THEN 'Allergy'
        ELSE 'Other'
    END as medication_category,

    -- Dosage complexity analysis
    CASE
        WHEN pe.dosage LIKE '%/%' OR pe.dosage LIKE '%as needed%' OR pe.dosage LIKE '%prn%' THEN 'Complex'
        WHEN pe.dosage LIKE '%twice%' OR pe.dosage LIKE '%three%' OR pe.dosage LIKE '%four%' THEN 'Multiple Daily'
        WHEN pe.dosage LIKE '%once%' OR pe.dosage LIKE '%daily%' THEN 'Simple'
        ELSE 'Standard'
    END as dosage_complexity,

    -- Prescription status based on appointment date
    CASE
        WHEN pe.appointment_date < CURRENT_DATE() - INTERVAL 90 DAY THEN 'Expired'
        WHEN pe.appointment_date < CURRENT_DATE() - INTERVAL 30 DAY THEN 'Active'
        ELSE 'Current'
    END as prescription_status,

    -- Medication strength analysis (for common medications)
    CASE
        WHEN LOWER(pe.dosage) LIKE '%mg%' THEN
            CASE
                WHEN SAFE_CAST(SPLIT(pe.dosage, ' ')[OFFSET(0)] AS INT64) > 100 THEN 'High'
                WHEN SAFE_CAST(SPLIT(pe.dosage, ' ')[OFFSET(0)] AS INT64) > 50 THEN 'Medium'
                ELSE 'Low'
            END
        WHEN LOWER(pe.dosage) LIKE '%mcg%' THEN
            CASE
                WHEN SAFE_CAST(SPLIT(pe.dosage, ' ')[OFFSET(0)] AS INT64) > 1000 THEN 'High'
                WHEN SAFE_CAST(SPLIT(pe.dosage, ' ')[OFFSET(0)] AS INT64) > 500 THEN 'Medium'
                ELSE 'Low'
            END
        ELSE 'Unknown'
    END as medication_strength,

    -- Controlled substance indicator
    CASE
        WHEN LOWER(pe.medication) LIKE '%oxycodone%' THEN true
        WHEN LOWER(pe.medication) LIKE '%morphine%' THEN true
        WHEN LOWER(pe.medication) LIKE '%fentanyl%' THEN true
        WHEN LOWER(pe.medication) LIKE '%adderall%' THEN true
        WHEN LOWER(pe.medication) LIKE '%xanax%' THEN true
        WHEN LOWER(pe.medication) LIKE '%vicodin%' THEN true
        ELSE false
    END as is_controlled_substance,

    -- Patient age group
    CASE
        WHEN pe.patient_age < 18 THEN 'Minor'
        WHEN pe.patient_age < 65 THEN 'Adult'
        ELSE 'Senior'
    END as patient_age_group,

    -- Prescription age in days
    DATE_DIFF(CURRENT_DATE(), pe.appointment_date, DAY) as prescription_age_days

FROM prescription_enhanced pe