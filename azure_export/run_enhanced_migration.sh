#!/bin/bash

# Enhanced Database Migration Script
# Adds derived columns and business intelligence to all tables

echo "Starting Enhanced Database Migration..."
echo "====================================="

# Run the enhanced migration
psql -h simple-database-test.postgres.database.azure.com \
     -U inuiVdDok6uEEtQUWACC \
     -d healthcare_migration \
     -f enhanced_migration.sql

echo ""
echo "Migration completed! Here are some examples of the new transformations:"
echo ""

# Show sample results
echo "=== DOCTOR EXPERIENCE LEVELS ==="
psql -h simple-database-test.postgres.database.azure.com \
     -U inuiVdDok6uEEtQUWACC \
     -d healthcare_migration \
     -c "SELECT name, specialty, experience_level, total_patients_served FROM doctors LIMIT 5;"

echo ""
echo "=== PATIENT AGE GROUPS AND LOYALTY ==="
psql -h simple-database-test.postgres.database.azure.com \
     -U inuiVdDok6uEEtQUWACC \
     -d healthcare_migration \
     -c "SELECT name, age, age_group, appointment_frequency, loyalty_status FROM patients LIMIT 5;"

echo ""
echo "=== APPOINTMENT STATUS AND URGENCY ==="
psql -h simple-database-test.postgres.database.azure.com \
     -U inuiVdDok6uEEtQUWACC \
     -d healthcare_migration \
     -c "SELECT appointment_date, appointment_status, urgency_level, season, day_of_week FROM appointments LIMIT 5;"

echo ""
echo "=== PRESCRIPTION CATEGORIES ==="
psql -h simple-database-test.postgres.database.azure.com \
     -U inuiVdDok6uEEtQUWACC \
     -d healthcare_migration \
     -c "SELECT medication, medication_category, dosage_complexity, prescription_status FROM prescriptions LIMIT 5;"

echo ""
echo "Enhanced migration completed successfully!"
echo "You can now query the new views: doctor_performance, patient_health_summary, appointment_analytics"