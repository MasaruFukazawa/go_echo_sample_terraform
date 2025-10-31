.PHONY: init plan apply destroy fmt validate clean shell up down

# Initialize Terraform
init:
	docker-compose run --rm terraform terraform init

# Run terraform plan
plan:
	docker-compose run --rm terraform terraform plan

# Apply terraform configuration
apply:
	docker-compose run --rm terraform terraform apply

# Apply with auto-approve
apply-auto:
	docker-compose run --rm terraform terraform apply -auto-approve

# Destroy infrastructure
destroy:
	docker-compose run --rm terraform terraform destroy

# Destroy with auto-approve
destroy-auto:
	docker-compose run --rm terraform terraform destroy -auto-approve

# Format terraform files
fmt:
	docker-compose run --rm terraform terraform fmt -recursive

# Validate terraform configuration
validate:
	docker-compose run --rm terraform terraform validate

# Clean up terraform files
clean:
	rm -rf .terraform
	rm -f .terraform.lock.hcl
	rm -f terraform.tfstate
	rm -f terraform.tfstate.backup

# Open interactive shell
shell:
	docker-compose run --rm terraform sh

# Start services
up:
	docker-compose up -d

# Stop services
down:
	docker-compose down

# Show help
help:
	@echo "Available targets:"
	@echo "  build        - Build Docker image"
	@echo "  init         - Initialize Terraform"
	@echo "  plan         - Run terraform plan"
	@echo "  apply        - Apply terraform configuration"
	@echo "  apply-auto   - Apply with auto-approve"
	@echo "  destroy      - Destroy infrastructure"
	@echo "  destroy-auto - Destroy with auto-approve"
	@echo "  fmt          - Format terraform files"
	@echo "  validate     - Validate terraform configuration"
	@echo "  clean        - Clean up terraform files"
	@echo "  shell        - Open interactive shell"
	@echo "  help         - Show this help message"
