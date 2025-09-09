{{ config(
    tags=['staging', 'tests']
) }}

-- Tests for Enhanced Appointments Staging Model

SELECT * FROM {{ ref('stg_appointments_enhanced') }}

-- Test 1: Check appointment status distribution
SELECT
    'Appointment status distribution' as test_name,
    appointment_status,
    COUNT(*) as count
FROM {{ ref('stg_appointments_enhanced') }}
GROUP BY appointment_status

UNION ALL

-- Test 2: Check urgency level assignments
SELECT
    'Urgency level distribution' as test_name,
    urgency_level,
    COUNT(*) as count
FROM {{ ref('stg_appointments_enhanced') }}
GROUP BY urgency_level

UNION ALL

-- Test 3: Check seasonal distribution
SELECT
    'Seasonal distribution' as test_name,
    season,
    COUNT(*) as count
FROM {{ ref('stg_appointments_enhanced') }}
GROUP BY season

UNION ALL

-- Test 4: Check weekend indicator logic
SELECT
    'Weekend vs weekday distribution' as test_name,
    CASE WHEN is_weekend THEN 'Weekend' ELSE 'Weekday' END as day_type,
    COUNT(*) as count
FROM {{ ref('stg_appointments_enhanced') }}
GROUP BY CASE WHEN is_weekend THEN 'Weekend' ELSE 'Weekday' END

UNION ALL

-- Test 5: Check patient age group distribution
SELECT
    'Patient age group distribution' as test_name,
    patient_age_group,
    COUNT(*) as count
FROM {{ ref('stg_appointments_enhanced') }}
GROUP BY patient_age_group

UNION ALL

-- Test 6: Check appointment age calculations
SELECT
    'Invalid appointment ages' as test_name,
    COUNT(*) as failed_records
FROM {{ ref('stg_appointments_enhanced') }}
WHERE appointment_age_days < -365 OR appointment_age_days > 365*5  -- Reasonable range