#!/bin/bash

# Quick Migration Setup - No GitHub Required
# Just set your credentials and run!

echo "🚀 Quick Healthcare Migration Setup"
echo "==================================="

# Step 1: Set your credentials
echo "📝 Step 1: Configure your credentials"
echo "Set these environment variables:"
echo ""
echo "# Google Cloud"
echo "export GCP_PROJECT_ID='your-actual-gcp-project-id'"
echo "export BQ_DATASET='healthcare_migration_prod'"
echo "export GOOGLE_APPLICATION_CREDENTIALS='/path/to/your/service-account.json'"
echo ""
echo "# Azure PostgreSQL"
echo "export SOURCE_DB_HOST='your-azure-postgres-host.database.azure.com'"
echo "export SOURCE_DB_USER='your-azure-username'"
echo "export SOURCE_DB_PASSWORD='your-azure-password'"
echo "export SOURCE_DB_NAME='healthcare_migration'"
echo ""
read -p "Have you set these environment variables? (y/n): " -n 1 -r
echo ""

if [[ ! $REPLY =~ ^[Yy]$ ]]; then
    echo "❌ Please set the environment variables first"
    exit 1
fi

# Step 2: Test connections
echo "🔍 Step 2: Testing connections..."

# Test BigQuery
echo "Testing BigQuery connection..."
bq ls "$GCP_PROJECT_ID:" > /dev/null 2>&1
if [ $? -eq 0 ]; then
    echo "✅ BigQuery connection successful"
else
    echo "❌ BigQuery connection failed"
    echo "Please check your GCP_PROJECT_ID and GOOGLE_APPLICATION_CREDENTIALS"
    exit 1
fi

# Test Azure PostgreSQL
echo "Testing Azure PostgreSQL connection..."
psql "host=$SOURCE_DB_HOST user=$SOURCE_DB_USER password=$SOURCE_DB_PASSWORD dbname=$SOURCE_DB_NAME" \
     -c "SELECT COUNT(*) FROM doctors;" > /dev/null 2>&1
if [ $? -eq 0 ]; then
    echo "✅ Azure PostgreSQL connection successful"
else
    echo "❌ Azure PostgreSQL connection failed"
    echo "Please check your Azure credentials"
    exit 1
fi

# Step 3: Run migration
echo "🏥 Step 3: Running migration..."
echo "This will take about 10-15 minutes..."
echo ""

# Run the full migration
./migrate_to_bigquery.sh

echo ""
echo "🎉 Migration Complete!"
echo "===================="
echo ""
echo "Your enhanced tables are now available in BigQuery:"
echo "• doctors (18 columns with intelligence)"
echo "• patients (20 columns with health insights)"
echo "• appointments (25 columns with scheduling intelligence)"
echo "• prescriptions (25 columns with medication insights)"
echo ""
echo "📊 Query your data:"
echo "bq query 'SELECT COUNT(*) FROM \`"$GCP_PROJECT_ID"."$BQ_DATASET".doctors\`'"