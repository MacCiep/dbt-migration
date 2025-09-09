-- Test to ensure appointment dates are reasonable (not too far in past or future)
SELECT 
    appointment_id,
    appointment_date
FROM {{ ref('stg_appointments') }}
WHERE appointment_date < '1990-01-01' 
   OR appointment_date > CURRENT_DATE + INTERVAL '2 years'
