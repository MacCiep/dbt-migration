#!/bin/bash

# Environment Setup Script
# Run this first to configure your credentials

echo "🔧 Healthcare Migration - Environment Setup"
echo "=========================================="

# Create .env file for credentials
echo "📝 Creating .env file..."
cat > .env << EOF
# Google Cloud Configuration
GCP_PROJECT_ID=your-actual-gcp-project-id
BQ_DATASET=healthcare_migration_prod
GOOGLE_APPLICATION_CREDENTIALS=/path/to/your/service-account.json

# Azure PostgreSQL Configuration
SOURCE_DB_HOST=your-azure-postgres-host.database.azure.com
SOURCE_DB_USER=your-azure-username
SOURCE_DB_PASSWORD=your-azure-password
SOURCE_DB_NAME=healthcare_migration
EOF

echo "✅ Created .env file"
echo ""
echo "📝 Please edit the .env file with your actual credentials:"
echo "nano .env"
echo ""
echo "🔍 Once configured, run:"
echo "./quick_migrate.sh"
echo ""
echo "Or run manually:"
echo "source .env && ./migrate_to_bigquery.sh"