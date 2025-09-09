-- Test to ensure all prescriptions have valid appointment references
SELECT 
    prescription_id,
    appointment_id
FROM {{ ref('stg_prescriptions') }}
WHERE appointment_id NOT IN (
    SELECT appointment_id 
    FROM {{ ref('stg_appointments') }}
    WHERE appointment_id IS NOT NULL
)
