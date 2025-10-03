fmt:
	terraform fmt -recursive

validate:
	@echo "Validating terraform configurations..."
	@for dir in dev prd; do \
		echo "Validating $$dir..."; \
		terraform -chdir=$$dir init -backend=false -upgrade >/dev/null 2>&1; \
		terraform -chdir=$$dir validate; \
	done

check: fmt validate
	@echo "Terraform check completed"
