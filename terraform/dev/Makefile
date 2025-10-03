# Data Migration Workflow Manual Execution Makefile

# Configuration values (synced with locals.tf)
PROJECT_ID := webbing-474000-n6
APPLICATION_NAME := migrate
ENV := dev
REGION := asia-northeast1
WORKFLOW_NAME := $(APPLICATION_NAME)-data-migrate-workflow

# Execute User table migration
migrate-user:
	@echo "Starting User table migration..."
	gcloud workflows run $(WORKFLOW_NAME) \
		--project=$(PROJECT_ID) \
		--location=$(REGION) \
		--data='{"migrate_type": "user"}'

# Check latest execution status
migrate-status:
	@echo "Checking latest migration execution status..."
	gcloud workflows executions describe-last \
		--project=$(PROJECT_ID) \
		--location=$(REGION) \
		--workflow=$(WORKFLOW_NAME)

# List execution history
migrate-list:
	@echo "Listing migration execution history..."
	gcloud workflows executions list \
		--project=$(PROJECT_ID) \
		--location=$(REGION) \
		--workflow=$(WORKFLOW_NAME) \
		--limit=10

# Show latest execution logs
migrate-logs:
	@echo "Showing latest execution logs..."
	gcloud workflows executions describe-last \
		--project=$(PROJECT_ID) \
		--location=$(REGION) \
		--workflow=$(WORKFLOW_NAME) \
		--format="value(result)"

# Show logs for specific execution ID
migrate-logs-by-id:
	@if [ -z "$(ID)" ]; then \
		echo "ERROR: Please specify execution ID: make migrate-logs-by-id ID=your-execution-id"; \
		exit 1; \
	fi
	@echo "Showing logs for execution ID: $(ID)..."
	gcloud workflows executions describe $(ID) \
		--project=$(PROJECT_ID) \
		--location=$(REGION) \
		--workflow=$(WORKFLOW_NAME) \
		--format="value(result)"

# Show configuration info
migrate-info:
	@echo "Migration configuration info:"
	@echo "  Project ID: $(PROJECT_ID)"
	@echo "  Application: $(APPLICATION_NAME)"
	@echo "  Environment: $(ENV)"
	@echo "  Region: $(REGION)"
	@echo "  Workflow: $(WORKFLOW_NAME)"

# Show help
help:
	@echo "Data Migration Workflow Commands:"
	@echo "  migrate-user      - Execute User table migration"
	@echo "  migrate-status    - Check latest execution status"
	@echo "  migrate-list      - List execution history"
	@echo "  migrate-logs      - Show latest execution logs"
	@echo "  migrate-logs-by-id ID=xxx - Show logs for specific execution ID"
	@echo "  migrate-info      - Show configuration info"
	@echo "  help              - Show this help"

.PHONY: migrate-user migrate-status migrate-list migrate-logs migrate-logs-by-id migrate-info help