{{ config(
    tags=['staging', 'tests']
) }}

-- Tests for Enhanced Patients Staging Model

SELECT * FROM {{ ref('stg_patients_enhanced') }}

-- Test 1: Check age calculations
SELECT
    'Invalid age calculations' as test_name,
    COUNT(*) as failed_records
FROM {{ ref('stg_patients_enhanced') }}
WHERE age < 0 OR age > 150

UNION ALL

-- Test 2: Check age group assignments
SELECT
    'Age group distribution' as test_name,
    age_group,
    COUNT(*) as count
FROM {{ ref('stg_patients_enhanced') }}
GROUP BY age_group

UNION ALL

-- Test 3: Check engagement score ranges
SELECT
    'Invalid engagement scores' as test_name,
    COUNT(*) as failed_records
FROM {{ ref('stg_patients_enhanced') }}
WHERE engagement_score < 0 OR engagement_score > 100

UNION ALL

-- Test 4: Check appointment frequency logic
SELECT
    'Appointment frequency distribution' as test_name,
    appointment_frequency,
    COUNT(*) as count
FROM {{ ref('stg_patients_enhanced') }}
GROUP BY appointment_frequency

UNION ALL

-- Test 5: Check loyalty status assignments
SELECT
    'Loyalty status distribution' as test_name,
    loyalty_status,
    COUNT(*) as count
FROM {{ ref('stg_patients_enhanced') }}
GROUP BY loyalty_status

UNION ALL

-- Test 6: Check health risk level distribution
SELECT
    'Health risk level distribution' as test_name,
    health_risk_level,
    COUNT(*) as count
FROM {{ ref('stg_patients_enhanced') }}
GROUP BY health_risk_level