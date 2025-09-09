-- Database Migration Script: Enhanced Transformations
-- Adds derived columns to all tables based on related data analysis

-- ===========================================
-- 1. DOCTORS TABLE ENHANCEMENTS
-- ===========================================

-- Add new columns to doctors table
ALTER TABLE doctors ADD COLUMN IF NOT EXISTS experience_level VARCHAR(20);
ALTER TABLE doctors ADD COLUMN IF NOT EXISTS total_patients_served INTEGER;
ALTER TABLE doctors ADD COLUMN IF NOT EXISTS avg_completion_rate DECIMAL(5,2);
ALTER TABLE doctors ADD COLUMN IF NOT EXISTS specialization_rank INTEGER;
ALTER TABLE doctors ADD COLUMN IF NOT EXISTS years_active INTEGER;

-- Update doctors with calculated values
UPDATE doctors SET
    total_patients_served = COALESCE(doctor_stats.unique_patients, 0),
    avg_completion_rate = COALESCE(doctor_stats.completion_rate, 0),
    specialization_rank = CASE
        WHEN doctor_stats.total_appointments > 50 THEN 1  -- Expert
        WHEN doctor_stats.total_appointments > 25 THEN 2  -- Advanced
        WHEN doctor_stats.total_appointments > 10 THEN 3  -- Intermediate
        ELSE 4  -- Junior
    END,
    years_active = EXTRACT(YEAR FROM CURRENT_DATE) - EXTRACT(YEAR FROM doctor_stats.first_appointment)
FROM (
    SELECT
        d.id,
        COUNT(DISTINCT a.patient_id) as unique_patients,
        COUNT(a.id) as total_appointments,
        MIN(a.appointment_date) as first_appointment,
        ROUND(
            (COUNT(CASE WHEN a.appointment_date < CURRENT_DATE THEN 1 END) * 100.0) /
            NULLIF(COUNT(a.id), 0), 2
        ) as completion_rate
    FROM doctors d
    LEFT JOIN appointments a ON d.id = a.doctor_id
    GROUP BY d.id
) doctor_stats
WHERE doctors.id = doctor_stats.id;

-- Set experience level based on appointment count
UPDATE doctors SET experience_level = CASE
    WHEN total_patients_served > 50 THEN 'Expert'
    WHEN total_patients_served > 25 THEN 'Advanced'
    WHEN total_patients_served > 10 THEN 'Experienced'
    WHEN total_patients_served > 5 THEN 'Intermediate'
    ELSE 'Junior'
END;

-- ===========================================
-- 2. PATIENTS TABLE ENHANCEMENTS
-- ===========================================

-- Add new columns to patients table
ALTER TABLE patients ADD COLUMN IF NOT EXISTS age INTEGER;
ALTER TABLE patients ADD COLUMN IF NOT EXISTS age_group VARCHAR(20);
ALTER TABLE patients ADD COLUMN IF NOT EXISTS appointment_frequency VARCHAR(20);
ALTER TABLE patients ADD COLUMN IF NOT EXISTS loyalty_status VARCHAR(20);
ALTER TABLE patients ADD COLUMN IF NOT EXISTS health_risk_level VARCHAR(20);
ALTER TABLE patients ADD COLUMN IF NOT EXISTS last_visit_date DATE;

-- Calculate patient metrics
UPDATE patients SET
    age = EXTRACT(YEAR FROM CURRENT_DATE) - EXTRACT(YEAR FROM date_of_birth),
    last_visit_date = patient_stats.last_appointment,
    appointment_frequency = CASE
        WHEN patient_stats.total_appointments >= 10 THEN 'Frequent'
        WHEN patient_stats.total_appointments >= 5 THEN 'Regular'
        WHEN patient_stats.total_appointments >= 2 THEN 'Occasional'
        ELSE 'New'
    END,
    loyalty_status = CASE
        WHEN patient_stats.days_since_last_visit <= 30 THEN 'Active'
        WHEN patient_stats.days_since_last_visit <= 90 THEN 'Regular'
        WHEN patient_stats.days_since_last_visit <= 180 THEN 'Occasional'
        ELSE 'Inactive'
    END,
    health_risk_level = CASE
        WHEN patient_stats.total_appointments >= 15 THEN 'High'
        WHEN patient_stats.total_appointments >= 8 THEN 'Medium'
        WHEN patient_stats.total_appointments >= 3 THEN 'Low'
        ELSE 'Minimal'
    END
FROM (
    SELECT
        p.id,
        COUNT(a.id) as total_appointments,
        MAX(a.appointment_date) as last_appointment,
        EXTRACT(DAY FROM CURRENT_DATE - MAX(a.appointment_date)) as days_since_last_visit
    FROM patients p
    LEFT JOIN appointments a ON p.id = a.patient_id
    GROUP BY p.id
) patient_stats
WHERE patients.id = patient_stats.id;

-- Set age groups
UPDATE patients SET age_group = CASE
    WHEN age < 18 THEN 'Minor'
    WHEN age < 65 THEN 'Adult'
    ELSE 'Senior'
END;

-- ===========================================
-- 3. APPOINTMENTS TABLE ENHANCEMENTS
-- ===========================================

-- Add new columns to appointments table
ALTER TABLE appointments ADD COLUMN IF NOT EXISTS appointment_status VARCHAR(20);
ALTER TABLE appointments ADD COLUMN IF NOT EXISTS urgency_level VARCHAR(20);
ALTER TABLE appointments ADD COLUMN IF NOT EXISTS season VARCHAR(20);
ALTER TABLE appointments ADD COLUMN IF NOT EXISTS day_of_week VARCHAR(20);
ALTER TABLE appointments ADD COLUMN IF NOT EXISTS is_weekend BOOLEAN;
ALTER TABLE appointments ADD COLUMN IF NOT EXISTS appointment_age_days INTEGER;

-- Update appointments with calculated values
UPDATE appointments SET
    appointment_status = CASE
        WHEN appointment_date < CURRENT_DATE THEN 'Completed'
        WHEN appointment_date = CURRENT_DATE THEN 'Today'
        ELSE 'Scheduled'
    END,
    urgency_level = CASE
        WHEN LOWER(reason) LIKE '%emergency%' THEN 'Emergency'
        WHEN LOWER(reason) LIKE '%urgent%' THEN 'Urgent'
        WHEN LOWER(reason) LIKE '%follow-up%' THEN 'Follow-up'
        WHEN LOWER(reason) LIKE '%check%' THEN 'Routine'
        ELSE 'Standard'
    END,
    season = CASE
        WHEN EXTRACT(MONTH FROM appointment_date) IN (12, 1, 2) THEN 'Winter'
        WHEN EXTRACT(MONTH FROM appointment_date) IN (3, 4, 5) THEN 'Spring'
        WHEN EXTRACT(MONTH FROM appointment_date) IN (6, 7, 8) THEN 'Summer'
        ELSE 'Fall'
    END,
    day_of_week = TO_CHAR(appointment_date, 'Day'),
    is_weekend = EXTRACT(DOW FROM appointment_date) IN (0, 6),
    appointment_age_days = EXTRACT(DAY FROM CURRENT_DATE - appointment_date);

-- ===========================================
-- 4. PRESCRIPTIONS TABLE ENHANCEMENTS
-- ===========================================

-- Add new columns to prescriptions table
ALTER TABLE prescriptions ADD COLUMN IF NOT EXISTS medication_category VARCHAR(50);
ALTER TABLE prescriptions ADD COLUMN IF NOT EXISTS dosage_complexity VARCHAR(20);
ALTER TABLE prescriptions ADD COLUMN IF NOT EXISTS prescription_status VARCHAR(20);
ALTER TABLE prescriptions ADD COLUMN IF NOT EXISTS medication_strength VARCHAR(20);
ALTER TABLE prescriptions ADD COLUMN IF NOT EXISTS is_controlled BOOLEAN;

-- Update prescriptions with calculated values
UPDATE prescriptions SET
    medication_category = CASE
        WHEN LOWER(medication) LIKE '%pain%' OR LOWER(medication) LIKE '%analgesic%' THEN 'Pain Relief'
        WHEN LOWER(medication) LIKE '%antibiotic%' THEN 'Antibiotic'
        WHEN LOWER(medication) LIKE '%antidepressant%' THEN 'Mental Health'
        WHEN LOWER(medication) LIKE '%blood pressure%' OR LOWER(medication) LIKE '%hypertension%' THEN 'Cardiovascular'
        WHEN LOWER(medication) LIKE '%diabetes%' OR LOWER(medication) LIKE '%insulin%' THEN 'Diabetes'
        WHEN LOWER(medication) LIKE '%cholesterol%' THEN 'Cholesterol'
        WHEN LOWER(medication) LIKE '%vitamin%' THEN 'Supplement'
        ELSE 'Other'
    END,
    dosage_complexity = CASE
        WHEN dosage LIKE '%/%' OR dosage LIKE '%as needed%' THEN 'Complex'
        WHEN dosage LIKE '%twice%' OR dosage LIKE '%three%' THEN 'Multiple Daily'
        WHEN dosage LIKE '%once%' THEN 'Simple'
        ELSE 'Standard'
    END,
    prescription_status = CASE
        WHEN appointment_date < CURRENT_DATE - INTERVAL '30 days' THEN 'Active'
        WHEN appointment_date < CURRENT_DATE - INTERVAL '90 days' THEN 'Expired'
        ELSE 'Current'
    END,
    medication_strength = CASE
        WHEN LOWER(dosage) LIKE '%mg%' THEN
            CASE
                WHEN CAST(SPLIT_PART(dosage, ' ', 1) AS INTEGER) > 100 THEN 'High'
                WHEN CAST(SPLIT_PART(dosage, ' ', 1) AS INTEGER) > 50 THEN 'Medium'
                ELSE 'Low'
            END
        ELSE 'Unknown'
    END,
    is_controlled = LOWER(medication) LIKE '%oxycodone%' OR
                    LOWER(medication) LIKE '%morphine%' OR
                    LOWER(medication) LIKE '%fentanyl%' OR
                    LOWER(medication) LIKE '%adderall%'
FROM appointments a
WHERE prescriptions.appointment_id = a.id;

-- ===========================================
-- 5. CREATE SUMMARY VIEWS FOR EASY ANALYSIS
-- ===========================================

-- Doctor Performance Summary
CREATE OR REPLACE VIEW doctor_performance AS
SELECT
    d.id,
    d.name,
    d.specialty,
    d.experience_level,
    d.total_patients_served,
    d.avg_completion_rate,
    d.specialization_rank,
    COUNT(a.id) as total_appointments,
    COUNT(p.id) as total_prescriptions
FROM doctors d
LEFT JOIN appointments a ON d.id = a.doctor_id
LEFT JOIN prescriptions p ON a.id = p.appointment_id
GROUP BY d.id, d.name, d.specialty, d.experience_level,
         d.total_patients_served, d.avg_completion_rate, d.specialization_rank;

-- Patient Health Summary
CREATE OR REPLACE VIEW patient_health_summary AS
SELECT
    p.id,
    p.name,
    p.age,
    p.age_group,
    p.gender,
    p.appointment_frequency,
    p.loyalty_status,
    p.health_risk_level,
    COUNT(a.id) as total_appointments,
    COUNT(pr.id) as total_prescriptions,
    MAX(a.appointment_date) as last_visit
FROM patients p
LEFT JOIN appointments a ON p.id = a.patient_id
LEFT JOIN prescriptions pr ON a.id = pr.appointment_id
GROUP BY p.id, p.name, p.age, p.age_group, p.gender,
         p.appointment_frequency, p.loyalty_status, p.health_risk_level;

-- Appointment Analytics
CREATE OR REPLACE VIEW appointment_analytics AS
SELECT
    a.id,
    a.appointment_date,
    a.appointment_status,
    a.urgency_level,
    a.season,
    a.day_of_week,
    a.is_weekend,
    p.name as patient_name,
    p.age_group as patient_age_group,
    d.name as doctor_name,
    d.specialty,
    d.experience_level,
    COUNT(pr.id) as prescriptions_count
FROM appointments a
JOIN patients p ON a.patient_id = p.id
JOIN doctors d ON a.doctor_id = d.id
LEFT JOIN prescriptions pr ON a.id = pr.appointment_id
GROUP BY a.id, a.appointment_date, a.appointment_status, a.urgency_level,
         a.season, a.day_of_week, a.is_weekend, p.name, p.age_group,
         d.name, d.specialty, d.experience_level;

-- ===========================================
-- 6. ADD INDEXES FOR PERFORMANCE
-- ===========================================

CREATE INDEX IF NOT EXISTS idx_doctors_experience ON doctors(experience_level);
CREATE INDEX IF NOT EXISTS idx_patients_age_group ON patients(age_group);
CREATE INDEX IF NOT EXISTS idx_appointments_status ON appointments(appointment_status);
CREATE INDEX IF NOT EXISTS idx_appointments_date ON appointments(appointment_date);
CREATE INDEX IF NOT EXISTS idx_prescriptions_category ON prescriptions(medication_category);

-- ===========================================
-- MIGRATION COMPLETE
-- ===========================================

-- Display summary of transformations
SELECT 'Migration completed successfully!' as status;
SELECT
    'Doctors enhanced with experience metrics' as transformation,
    COUNT(*) as records_updated
FROM doctors
WHERE experience_level IS NOT NULL
UNION ALL
SELECT
    'Patients enhanced with age and loyalty metrics',
    COUNT(*)
FROM patients
WHERE age_group IS NOT NULL
UNION ALL
SELECT
    'Appointments enhanced with status and timing',
    COUNT(*)
FROM appointments
WHERE appointment_status IS NOT NULL
UNION ALL
SELECT
    'Prescriptions enhanced with categories',
    COUNT(*)
FROM prescriptions
WHERE medication_category IS NOT NULL;