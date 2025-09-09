{{ config(
    tags=['staging', 'tests']
) }}

-- Tests for Enhanced Doctors Staging Model

SELECT * FROM {{ ref('stg_doctors_enhanced') }}

-- Test 1: Check that all doctors have required fields
SELECT
    'Missing doctor names' as test_name,
    COUNT(*) as failed_records
FROM {{ ref('stg_doctors_enhanced') }}
WHERE name IS NULL OR TRIM(name) = ''

UNION ALL

-- Test 2: Check experience level distribution
SELECT
    'Experience level distribution' as test_name,
    experience_level,
    COUNT(*) as count
FROM {{ ref('stg_doctors_enhanced') }}
GROUP BY experience_level

UNION ALL

-- Test 3: Check that total_patients_served is reasonable
SELECT
    'Unreasonable patient counts' as test_name,
    COUNT(*) as failed_records
FROM {{ ref('stg_doctors_enhanced') }}
WHERE total_patients_served < 0 OR total_patients_served > 1000

UNION ALL

-- Test 4: Check completion rate is within valid range
SELECT
    'Invalid completion rates' as test_name,
    COUNT(*) as failed_records
FROM {{ ref('stg_doctors_enhanced') }}
WHERE completion_rate_pct < 0 OR completion_rate_pct > 100

UNION ALL

-- Test 5: Check that years_active is reasonable
SELECT
    'Unreasonable years active' as test_name,
    COUNT(*) as failed_records
FROM {{ ref('stg_doctors_enhanced') }}
WHERE years_active < 0 OR years_active > 50