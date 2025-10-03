# Data Migration Workflow Manual Execution Makefile

# Configuration values (synced with locals.tf)
PROJECT_ID := webbing-474000-n6
APPLICATION_NAME := migrate
ENV := dev
REGION := asia-northeast1
WORKFLOW_NAME := $(APPLICATION_NAME)-data-migrate-workflow

ROOT_DIR := $(abspath ../..)
REPOSITORY := $(APPLICATION_NAME)
IMAGE_NAME := $(APPLICATION_NAME)
IMAGE_TAG ?= $(shell git -C $(ROOT_DIR) rev-parse --short HEAD)
IMAGE_URI := $(REGION)-docker.pkg.dev/$(PROJECT_ID)/$(REPOSITORY)/$(IMAGE_NAME):$(IMAGE_TAG)

.PHONY: docker-migrate
docker-migrate:
	gcloud auth configure-docker $(REGION)-docker.pkg.dev
	docker buildx build \
		--platform=linux/amd64 \
		-f $(ROOT_DIR)/packages/migrate/Dockerfile \
		-t $(IMAGE_URI) \
		--push \
		$(ROOT_DIR)
	docker push $(IMAGE_URI)
	gcloud run jobs update $(APPLICATION_NAME)-migrate \
		--project=$(PROJECT_ID) \
		--region=$(REGION) \
		--image=$(IMAGE_URI)
	@echo "Updated Cloud Run job image to $(IMAGE_URI)"

migrate-user:
	@echo "Starting User table migration..."
	gcloud workflows run $(WORKFLOW_NAME) \
		--project=$(PROJECT_ID) \
		--location=$(REGION) \
		--data='{"migrate_type": "user"}'
