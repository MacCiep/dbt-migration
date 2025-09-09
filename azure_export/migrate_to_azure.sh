#!/bin/bash

# Navigate to the directory with the files
cd /Users/maciejciepluch/migration_project/azure_export

# Connect to Azure PostgreSQL and run all commands
psql -h simple-database-test.postgres.database.azure.com \
     -U inuiVdDok6uEEtQUWACC \
     -d healthcare_migration \
     -c "DROP TABLE IF EXISTS prescriptions CASCADE;" \
     -c "DROP TABLE IF EXISTS appointments CASCADE;" \
     -c "DROP TABLE IF EXISTS doctors CASCADE;" \
     -c "DROP TABLE IF EXISTS patients CASCADE;" \
     -f '/Users/maciejciepluch/migration_project/azure_export/create_tables_fixed.sql'

# Then connect to the new database for data import
psql -h simple-database-test.postgres.database.azure.com \
     -U inuiVdDok6uEEtQUWACC \
     -d healthcare_migration \
     -c "\copy patients FROM '/Users/maciejciepluch/migration_project/azure_export/patients.csv' WITH CSV HEADER;" \
     -c "\copy doctors FROM '/Users/maciejciepluch/migration_project/azure_export/doctors.csv' WITH CSV HEADER;" \
     -c "\copy appointments FROM '/Users/maciejciepluch/migration_project/azure_export/appointments.csv' WITH CSV HEADER;" \
     -c "\copy prescriptions FROM '/Users/maciejciepluch/migration_project/azure_export/prescriptions.csv' WITH CSV HEADER;"
