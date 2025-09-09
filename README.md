# 🏥 Healthcare Migration Project: Azure → Google BigQuery

A comprehensive dbt-powered migration solution that transforms basic healthcare data into business intelligence goldmines.

## � Project Overview

This project migrates healthcare data from Azure PostgreSQL to Google BigQuery while applying advanced transformations to create actionable business insights. The migration enhances raw data with 15+ calculated fields per table, comprehensive testing, and automated documentation.

## 🏗️ Architecture

```
Azure PostgreSQL (Source)
├── doctors (basic)
├── patients (basic)
├── appointments (basic)
└── prescriptions (basic)

         ↓ dbt Transformation Pipeline

Google BigQuery (Target)
├── mart_doctor_performance (enhanced)
├── mart_patient_health (enhanced)
├── mart_appointment_analytics_enhanced (enhanced)
└── mart_prescription_analytics_enhanced (enhanced)
```

## ✨ Enhanced Features

### 👨‍⚕️ Doctor Performance Analytics
- **Experience Levels**: Junior → Experienced → Advanced → Expert
- **Performance Metrics**: Completion rates, patient load, specialization ranking
- **Business Insights**: Workload optimization, capacity planning
- **KPIs**: Appointment efficiency, patient satisfaction indicators

### 🏥 Patient Health Segmentation
- **Risk Stratification**: Minimal → Low → Medium → High → Very High
- **Engagement Scoring**: 0-100 based on visit frequency and recency
- **Loyalty Classification**: New → Occasional → Regular → Active
- **Cost Prediction**: Healthcare utilization forecasting

### � Appointment Intelligence
- **Scheduling Optimization**: Workload balancing, capacity planning
- **Demand Forecasting**: Seasonal patterns, peak period identification
- **Patient Flow**: Loyalty tiers, visit sequencing
- **Operational Efficiency**: After-hours analysis, weekend utilization

### 💊 Prescription Analytics
- **Medication Categories**: Therapeutic classification system
- **Risk Monitoring**: Controlled substance tracking, polypharmacy alerts
- **Cost Management**: High-cost medication identification
- **Adherence Tracking**: Prescription status and renewal alerts

## 🚀 Quick Start

### Prerequisites
- Google Cloud Project with BigQuery enabled
- Service account with BigQuery admin permissions
- Azure PostgreSQL database access
- dbt-core installed

### Environment Setup

```bash
# Clone and setup
cd healthcare_migration
python -m venv venv
source venv/bin/activate
pip install -r requirements.txt

# Set environment variables
export GCP_PROJECT_ID="your-gcp-project"
export BQ_DATASET="healthcare_migration_prod"
export GOOGLE_APPLICATION_CREDENTIALS="/path/to/service-account.json"
export SOURCE_DB_HOST="your-azure-postgres-host"
export SOURCE_DB_USER="your-azure-user"
export SOURCE_DB_PASSWORD="your-azure-password"
export SOURCE_DB_NAME="healthcare_migration"
```

### Run Migration

```bash
# Make script executable
chmod +x migrate_to_bigquery.sh

# Execute migration
./migrate_to_bigquery.sh
```

Or use the quick migration script:

```bash
# Quick migration with environment setup
chmod +x quick_migrate.sh
./quick_migrate.sh
```

## 📊 Data Models

### Staging Layer (`stg_*`)
Raw data with initial enhancements and data quality checks.

### Intermediate Layer (`int_*`)
Reusable business logic and complex calculations.

### Mart Layer (`mart_*`)
Final business-facing tables with all transformations applied.

## 🧪 Testing Strategy

### Automated Tests
- **Data Quality**: Null checks, range validation, referential integrity
- **Business Logic**: Calculation accuracy, categorization rules
- **Performance**: Query optimization, indexing validation

### Test Categories
```sql
-- Example test structure
SELECT
    'Invalid age calculations' as test_name,
    COUNT(*) as failed_records
FROM {{ ref('stg_patients_enhanced') }}
WHERE age < 0 OR age > 150
```

## 📈 Business Intelligence

### Key Metrics Dashboard
- **Doctor Performance**: Utilization rates, patient satisfaction
- **Patient Health**: Risk distribution, engagement trends
- **Appointment Analytics**: Scheduling efficiency, demand patterns
- **Prescription Insights**: Cost analysis, medication safety

### Sample Queries

```sql
-- Top performing doctors
SELECT name, experience_level, total_patients_served, completion_rate_pct
FROM mart_doctor_performance
ORDER BY performance_percentile DESC
LIMIT 10;

-- High-risk patients needing attention
SELECT name, age, health_risk_level, total_appointments, last_visit_date
FROM mart_patient_health
WHERE health_risk_level IN ('High', 'Very High')
ORDER BY days_since_last_visit DESC;

-- Appointment scheduling insights
SELECT appointment_date, doctor_workload_category, demand_indicator, seasonal_insight
FROM mart_appointment_analytics_enhanced
WHERE appointment_status = 'Scheduled'
ORDER BY appointment_date;
```

## 🔧 Configuration

### dbt Profiles
```yaml
# profiles.yml
healthcare_migration:
  target: bigquery_prod
  outputs:
    bigquery_prod:
      type: bigquery
      project: "{{ env_var('GCP_PROJECT_ID') }}"
      dataset: "{{ env_var('BQ_DATASET') }}"
      keyfile: "{{ env_var('GOOGLE_APPLICATION_CREDENTIALS') }}"
```

### Environment Variables
- `GCP_PROJECT_ID`: Google Cloud Project ID
- `BQ_DATASET`: BigQuery dataset name
- `GOOGLE_APPLICATION_CREDENTIALS`: Path to service account JSON
- `SOURCE_DB_*`: Azure PostgreSQL connection details

## 📚 Documentation

### Auto-generated Docs
```bash
# Generate and serve documentation
dbt docs generate
dbt docs serve
```

### Model Documentation
Each model includes:
- **Business Purpose**: Why the transformation exists
- **Calculation Logic**: How metrics are computed
- **Business Rules**: Categorization and classification rules
- **Usage Examples**: Sample queries and use cases

## 🛠️ Development Commands

```bash
# Migration commands
make migrate               # Run BigQuery migration
make quick-migrate         # Run quick migration with setup
make env-setup             # Copy environment template

# dbt commands
make dbt-run               # Run all models
make dbt-test              # Run all tests
make dbt-docs              # Generate and serve docs
make dbt-clean             # Clean compiled files

# Project commands
make setup                 # Initial project setup
make lint                  # Lint SQL files
make format                # Format SQL files
make test-all              # Run all tests and checks
make clean                 # Clean all generated files
```

## 📋 Environment Variables

Required environment variables (see `.env.example`):

- **GCP Configuration**: GCP_PROJECT_ID, GOOGLE_APPLICATION_CREDENTIALS, BQ_DATASET
- **Source Database**: SOURCE_DB_HOST, SOURCE_DB_USER, SOURCE_DB_PASSWORD, SOURCE_DB_NAME
- **Migration Settings**: MIGRATION_BATCH_SIZE, MIGRATION_MAX_WORKERS

## 🤝 Contributing

### Development Workflow
1. Create feature branch
2. Add tests for new transformations
3. Update documentation
4. Run full test suite
5. Submit pull request

### Code Standards
- Use descriptive model names
- Include comprehensive comments
- Add business context to transformations
- Follow dbt best practices

## 📄 License

This project is licensed under the MIT License - see the LICENSE file for details.

## 🆘 Troubleshooting

### Common Issues

**Connection Errors**
```bash
# Test BigQuery connection
bq show $GCP_PROJECT_ID:$BQ_DATASET

# Test Azure connection
psql "host=$SOURCE_DB_HOST user=$SOURCE_DB_USER dbname=$SOURCE_DB_NAME" -c "SELECT 1;"
```

**Test Failures**
```bash
# Run specific tests
dbt test --models model_name

# Debug test results
dbt test --store-failures
```

**Performance Issues**
```bash
# Check query performance
bq query --use_legacy_sql=false "SELECT * FROM \`region-us\`.INFORMATION_SCHEMA.JOBS_BY_PROJECT LIMIT 10;"

# Optimize dbt models
dbt run --models model_name --threads 1
```

## 🎯 Success Metrics

- **Data Quality**: 100% test pass rate
- **Performance**: Query response time < 5 seconds
- **Completeness**: All source records migrated
- **Accuracy**: Business logic validation passed
- **Usability**: Self-documenting transformations

---

**Built with ❤️ using dbt, Google BigQuery, and healthcare domain expertise**
