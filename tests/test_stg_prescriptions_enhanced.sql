{{ config(
    tags=['staging', 'tests']
) }}

-- Tests for Enhanced Prescriptions Staging Model

SELECT * FROM {{ ref('stg_prescriptions_enhanced') }}

-- Test 1: Check medication category distribution
SELECT
    'Medication category distribution' as test_name,
    medication_category,
    COUNT(*) as count
FROM {{ ref('stg_prescriptions_enhanced') }}
GROUP BY medication_category

UNION ALL

-- Test 2: Check dosage complexity distribution
SELECT
    'Dosage complexity distribution' as test_name,
    dosage_complexity,
    COUNT(*) as count
FROM {{ ref('stg_prescriptions_enhanced') }}
GROUP BY dosage_complexity

UNION ALL

-- Test 3: Check prescription status distribution
SELECT
    'Prescription status distribution' as test_name,
    prescription_status,
    COUNT(*) as count
FROM {{ ref('stg_prescriptions_enhanced') }}
GROUP BY prescription_status

UNION ALL

-- Test 4: Check controlled substance identification
SELECT
    'Controlled substance distribution' as test_name,
    CASE WHEN is_controlled_substance THEN 'Controlled' ELSE 'Non-Controlled' END as substance_type,
    COUNT(*) as count
FROM {{ ref('stg_prescriptions_enhanced') }}
GROUP BY CASE WHEN is_controlled_substance THEN 'Controlled' ELSE 'Non-Controlled' END

UNION ALL

-- Test 5: Check medication strength distribution
SELECT
    'Medication strength distribution' as test_name,
    medication_strength,
    COUNT(*) as count
FROM {{ ref('stg_prescriptions_enhanced') }}
GROUP BY medication_strength

UNION ALL

-- Test 6: Check patient age group distribution
SELECT
    'Patient age group distribution' as test_name,
    patient_age_group,
    COUNT(*) as count
FROM {{ ref('stg_prescriptions_enhanced') }}
GROUP BY patient_age_group