.DEFAULT_GOAL := help

up: ## Start the stack
	docker compose up -d

down: ## Stop the stack
	docker compose down

ps: ## Show container status
	docker compose ps

logs: ## Tail all logs
	docker compose logs -f --tail=100

validate: ## Validate the compose file against .env.example
	cp -n .env.example .env || true
	docker compose config -q

smoke: ## Check every web endpoint
	./scripts/smoke.sh

help: ## Show this help
	@grep -E '^[a-zA-Z_-]+:.*?## ' $(MAKEFILE_LIST) | awk 'BEGIN {FS = ":.*?## "}; {printf "%-10s %s\n", $$1, $$2}'
