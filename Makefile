.PHONY: help setup test test-auth test-integration test-smoke clean report

# Colors for output
GREEN  := \033[0;32m
YELLOW := \033[0;33m
NC     := \033[0m # No Color

help: ## Show this help message
	@echo '$(GREEN)Available targets:$(NC)'
	@grep -E '^[a-zA-Z_-]+:.*?## .*$$' $(MAKEFILE_LIST) | awk 'BEGIN {FS = ":.*?## "}; {printf "  $(YELLOW)%-20s$(NC) %s\n", $$1, $$2}'

setup: ## Setup virtual environment and install dependencies
	@echo "$(GREEN)Setting up virtual environment...$(NC)"
	python3 -m venv venv
	. venv/bin/activate && pip install --upgrade pip
	. venv/bin/activate && pip install -r requirements.txt
	@echo "$(GREEN)Setup complete! Activate with: source venv/bin/activate$(NC)"

test: ## Run all tests
	@echo "$(GREEN)Running all tests...$(NC)"
	. venv/bin/activate && robot --outputdir results tests/

test-register: ## Run registration tests
	@echo "$(GREEN)Running registration tests...$(NC)"
	. venv/bin/activate && robot --outputdir results tests/auth/register_tests.robot

test-login: ## Run login tests
	@echo "$(GREEN)Running login tests...$(NC)"
	. venv/bin/activate && robot --outputdir results tests/auth/login_tests.robot

test-password: ## Run password tests
	@echo "$(GREEN)Running password tests...$(NC)"
	. venv/bin/activate && robot --outputdir results tests/auth/password_tests.robot

test-auth: ## Run all auth tests
	@echo "$(GREEN)Running all auth tests...$(NC)"
	. venv/bin/activate && robot --outputdir results tests/auth/

test-integration: ## Run integration tests
	@echo "$(GREEN)Running integration tests...$(NC)"
	. venv/bin/activate && robot --outputdir results tests/integration/

test-smoke: ## Run smoke tests only
	@echo "$(GREEN)Running smoke tests...$(NC)"
	. venv/bin/activate && robot --outputdir results --include smoke tests/

test-positive: ## Run positive tests only
	@echo "$(GREEN)Running positive tests...$(NC)"
	. venv/bin/activate && robot --outputdir results --include positive tests/

test-negative: ## Run negative tests only
	@echo "$(GREEN)Running negative tests...$(NC)"
	. venv/bin/activate && robot --outputdir results --include negative tests/

test-dev: ## Run tests in dev environment
	@echo "$(GREEN)Running tests in DEV environment...$(NC)"
	. venv/bin/activate && robot --outputdir results --variable ENV:dev tests/

test-staging: ## Run tests in staging environment
	@echo "$(GREEN)Running tests in STAGING environment...$(NC)"
	. venv/bin/activate && robot --outputdir results --variable ENV:staging tests/

test-prod: ## Run smoke tests in production (safe tests only)
	@echo "$(YELLOW)Running SMOKE tests in PRODUCTION...$(NC)"
	. venv/bin/activate && robot --outputdir results --variable ENV:prod --include smoke tests/

clean: ## Clean test results and cache
	@echo "$(GREEN)Cleaning up...$(NC)"
	rm -rf results/*.html results/*.xml results/*.log
	find . -type d -name "__pycache__" -exec rm -rf {} + 2>/dev/null || true
	find . -type f -name "*.pyc" -delete 2>/dev/null || true

clean-all: clean ## Clean everything including venv
	@echo "$(GREEN)Cleaning everything...$(NC)"
	rm -rf venv/
	rm -rf results/

report: ## Open latest test report in browser
	@echo "$(GREEN)Opening test report...$(NC)"
	@open results/report.html || xdg-open results/report.html || start results/report.html

log: ## Open latest test log in browser
	@echo "$(GREEN)Opening test log...$(NC)"
	@open results/log.html || xdg-open results/log.html || start results/log.html

install: setup ## Alias for setup

run: test ## Alias for test

check: ## Check if environment is ready
	@echo "$(GREEN)Checking environment...$(NC)"
	@command -v python3 >/dev/null 2>&1 || { echo "Python3 is not installed"; exit 1; }
	@[ -d venv ] && echo "✓ Virtual environment exists" || echo "✗ Virtual environment not found (run: make setup)"
	@[ -f requirements.txt ] && echo "✓ requirements.txt exists" || echo "✗ requirements.txt not found"
	@echo "$(GREEN)Environment check complete$(NC)"


