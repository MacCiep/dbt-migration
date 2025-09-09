#!/bin/bash

# Healthcare Migration Script: Azure PostgreSQL to Google BigQuery
# This script orchestrates the complete migration process with enhanced transformations

set -e  # Exit on any error

echo "🏥 Healthcare Migration: Azure → Google BigQuery"
echo "=================================================="

# Configuration
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
PROJECT_ROOT="$(dirname "$SCRIPT_DIR")"

# Environment variables (set these before running)
# export GCP_PROJECT_ID="your-gcp-project"
# export BQ_DATASET="healthcare_migration_prod"
# export GOOGLE_APPLICATION_CREDENTIALS="/path/to/service-account.json"
# export SOURCE_DB_HOST="your-azure-postgres-host"
# export SOURCE_DB_USER="your-azure-user"
# export SOURCE_DB_PASSWORD="your-azure-password"
# export SOURCE_DB_NAME="healthcare_migration"

echo "📋 Step 1: Validating environment..."
# Check required environment variables
required_vars=("GCP_PROJECT_ID" "BQ_DATASET" "GOOGLE_APPLICATION_CREDENTIALS")
for var in "${required_vars[@]}"; do
    if [[ -z "${!var}" ]]; then
        echo "❌ Error: $var environment variable is not set"
        exit 1
    fi
done

echo "✅ Environment validation passed"

echo ""
echo "🔍 Step 2: Checking source data in Azure..."
# Test connection to Azure PostgreSQL
psql "host=$SOURCE_DB_HOST user=$SOURCE_DB_USER password=$SOURCE_DB_PASSWORD dbname=$SOURCE_DB_NAME" \
     -c "SELECT 'doctors' as table_name, COUNT(*) as record_count FROM doctors
         UNION ALL
         SELECT 'patients', COUNT(*) FROM patients
         UNION ALL
         SELECT 'appointments', COUNT(*) FROM appointments
         UNION ALL
         SELECT 'prescriptions', COUNT(*) FROM prescriptions;" || {
    echo "❌ Failed to connect to Azure PostgreSQL"
    exit 1
}

echo "✅ Source data validation passed"

echo ""
echo "🏗️ Step 3: Setting up dbt environment..."
cd "$PROJECT_ROOT"

# Install dbt dependencies if needed
if [[ ! -d "dbt_packages" ]]; then
    echo "Installing dbt dependencies..."
    dbt deps
fi

echo "✅ dbt environment ready"

echo ""
echo "🎯 Step 4: Running dbt models for BigQuery migration..."

# Set dbt profile to BigQuery
export DBT_PROFILES_DIR="$PROJECT_ROOT"
export DBT_TARGET="bigquery_prod"

# Run the enhanced models
echo "Running enhanced staging models..."
dbt run --models tag:staging --target bigquery_prod

echo "Running intermediate models..."
dbt run --models tag:intermediate --target bigquery_prod

echo "Running mart models..."
dbt run --models tag:marts --target bigquery_prod

echo "✅ dbt models executed successfully"

echo ""
echo "🧪 Step 5: Running comprehensive tests..."
dbt test --target bigquery_prod

echo "✅ All tests passed"

echo ""
echo "📊 Step 6: Generating documentation..."
dbt docs generate --target bigquery_prod

echo "✅ Documentation generated"

echo ""
echo "📈 Step 7: Running data quality checks..."

# Check record counts in BigQuery
echo "Verifying data in BigQuery..."
bq query --use_legacy_sql=false \
    "SELECT 'doctors' as table_name, COUNT(*) as record_count FROM \`$GCP_PROJECT_ID.$BQ_DATASET.mart_doctor_performance\`
     UNION ALL
     SELECT 'patients', COUNT(*) FROM \`$GCP_PROJECT_ID.$BQ_DATASET.mart_patient_health\`
     UNION ALL
     SELECT 'appointments', COUNT(*) FROM \`$GCP_PROJECT_ID.$BQ_DATASET.mart_appointment_analytics_enhanced\`
     UNION ALL
     SELECT 'prescriptions', COUNT(*) FROM \`$GCP_PROJECT_ID.$BQ_DATASET.mart_prescription_analytics_enhanced\`"

echo "✅ Data quality checks completed"

echo ""
echo "🎉 MIGRATION COMPLETED SUCCESSFULLY!"
echo "===================================="
echo ""
echo "📋 Migration Summary:"
echo "• Source: Azure PostgreSQL (4 basic tables)"
echo "• Target: Google BigQuery (4 enhanced marts)"
echo "• Transformations: 15+ calculated fields per table"
echo "• Tests: Comprehensive validation suite"
echo "• Documentation: Auto-generated dbt docs"
echo ""
echo "🔗 Access your enhanced data:"
echo "• BigQuery Dataset: $BQ_DATASET"
echo "• Project: $GCP_PROJECT_ID"
echo ""
echo "📚 View documentation:"
echo "• Run: dbt docs serve"
echo "• Open: http://localhost:8080"
echo ""
echo "🧪 Run additional tests:"
echo "• dbt test --target bigquery_prod"
echo ""
echo "✨ Enhanced Features Available:"
echo "• Doctor performance analytics with experience levels"
echo "• Patient health segmentation and risk stratification"
echo "• Appointment scheduling optimization insights"
echo "• Prescription medication category analysis"
echo "• Business intelligence dashboards ready"
echo ""
echo "🚀 Next Steps:"
echo "1. Connect BI tools to BigQuery dataset"
echo "2. Create dashboards with the enhanced metrics"
echo "3. Set up automated refresh schedules"
echo "4. Monitor data quality and performance"