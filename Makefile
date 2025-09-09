# Healthcare Migration Project Makefile

.PHONY: help setup clean

# Default target
help:
	@echo "🏥 Healthcare Migration Project Commands"
	@echo ""
	@echo "Setup Commands:"
	@echo "  setup          - Initial project setup and migration"
	@echo "  install        - Install Python dependencies"
	@echo "  env-setup      - Copy environment template"
	@echo ""
	@echo "Migration Commands:"
	@echo "  migrate        - Run BigQuery migration"
	@echo "  quick-migrate  - Run quick migration with setup"
	@echo ""
	@echo "dbt Commands:"
	@echo "  dbt-debug      - Test dbt connection"
	@echo "  dbt-deps       - Install dbt packages"
	@echo "  dbt-run        - Run all dbt models"
	@echo "  dbt-test       - Run all dbt tests"
	@echo "  dbt-seed       - Load seed data"
	@echo "  dbt-snapshot   - Run snapshots"
	@echo "  dbt-docs       - Generate and serve documentation"
	@echo "  dbt-clean      - Clean compiled files"
	@echo ""
	@echo "Development Commands:"
	@echo "  lint           - Lint SQL files"
	@echo "  format         - Format SQL files"
	@echo "  test-all       - Run all tests and checks"
	@echo "  clean          - Clean all generated files"

# Setup Commands
setup:
	@echo "🚀 Setting up Healthcare Migration Project..."
	@chmod +x quick_migrate.sh
	@./quick_migrate.sh --setup

install:
	@echo "📦 Installing Python dependencies..."
	@python3 -m venv venv
	@. venv/bin/activate && pip install -r requirements.txt

env-setup:
	@echo "🔧 Setting up environment file..."
	@if [ ! -f .env ]; then cp .env.example .env; echo "✅ Created .env file"; else echo "⚠️  .env already exists"; fi

# dbt Commands
dbt-debug:
	@echo "🔌 Testing dbt connection..."
	@. venv/bin/activate && dbt debug

dbt-deps:
	@echo "📦 Installing dbt packages..."
	@. venv/bin/activate && dbt deps

dbt-run:
	@echo "🏃 Running dbt models..."
	@. venv/bin/activate && dbt run

dbt-test:
	@echo "🧪 Running dbt tests..."
	@. venv/bin/activate && dbt test

dbt-seed:
	@echo "🌱 Loading seed data..."
	@. venv/bin/activate && dbt seed

dbt-snapshot:
	@echo "📸 Running snapshots..."
	@. venv/bin/activate && dbt snapshot

dbt-docs:
	@echo "📚 Generating and serving dbt documentation..."
	@. venv/bin/activate && dbt docs generate && dbt docs serve

dbt-clean:
	@echo "🧹 Cleaning dbt compiled files..."
	@. venv/bin/activate && dbt clean

# Migration Commands (Direct BigQuery)
migrate:
	@echo "🚀 Running BigQuery migration..."
	@./migrate_to_bigquery.sh

quick-migrate:
	@echo "⚡ Running quick migration..."
	@./quick_migrate.sh

env-setup:
	@echo "� Setting up environment file..."
	@if [ ! -f .env ]; then cp .env.example .env; echo "✅ Created .env file"; else echo "⚠️  .env already exists"; fi

# Development Commands
lint:
	@echo "🔍 Linting SQL files..."
	@. venv/bin/activate && sqlfluff lint models/ tests/ --dialect postgres

format:
	@echo "💅 Formatting SQL files..."
	@. venv/bin/activate && sqlfluff fix models/ tests/ --dialect postgres

test-all: dbt-test lint
	@echo "✅ All tests and checks completed"

clean: dbt-clean
	@echo "🧹 Cleaning all generated files..."
	@rm -rf target/
	@rm -rf dbt_packages/
	@rm -rf logs/
	@find . -name "*.pyc" -delete
	@find . -name "__pycache__" -type d -exec rm -rf {} +

# Full pipeline commands
pipeline-run: dbt-seed dbt-run dbt-test
	@echo "🎯 Full pipeline completed successfully"

pipeline-fresh: dbt-clean dbt-deps dbt-seed dbt-run dbt-test
	@echo "🔄 Fresh pipeline run completed"

# Environment-specific runs
dev-run:
	@echo "🔧 Running development pipeline..."
	@. venv/bin/activate && dbt run --target dev

prod-run:
	@echo "🚀 Running production pipeline..."
	@. venv/bin/activate && dbt run --target prod
