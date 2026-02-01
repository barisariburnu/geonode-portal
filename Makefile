# GeoNode 5.0 Makefile
# Convenient commands for managing your GeoNode instance

.PHONY: help build up down restart logs status clean backup restore shell test

help: ## Show this help message
	@echo "GeoNode 5.0 - Available Commands"
	@echo "================================="
	@grep -E '^[a-zA-Z_-]+:.*?## .*$$' $(MAKEFILE_LIST) | sort | awk 'BEGIN {FS = ":.*?## "}; {printf "\033[36m%-20s\033[0m %s\n", $$1, $$2}'

build: ## Build Docker images
	docker compose build

up: ## Start all services
	docker compose up -d
	@echo "GeoNode is starting... Check status with 'make status'"

down: ## Stop all services
	docker compose down

down-volumes: ## Stop all services and remove volumes (⚠️ DELETES DATA!)
	@echo "⚠️  WARNING: This will delete all data!"
	@read -p "Are you sure? [y/N] " -n 1 -r; \
	echo; \
	if [[ $$REPLY =~ ^[Yy]$$ ]]; then \
		docker compose down -v; \
	fi

restart: ## Restart all services
	docker compose restart

restart-django: ## Restart Django service only
	docker compose restart django

restart-geoserver: ## Restart GeoServer service only
	docker compose restart geoserver

logs: ## Show logs from all services
	docker compose logs -f

logs-django: ## Show Django logs
	docker compose logs -f django

logs-geoserver: ## Show GeoServer logs
	docker compose logs -f geoserver

logs-db: ## Show database logs
	docker compose logs -f db

status: ## Show status of all services
	docker compose ps

shell: ## Open Django shell
	docker compose exec django python manage.py shell

bash: ## Open bash in Django container
	docker compose exec django bash

dbshell: ## Open PostgreSQL shell
	docker compose exec db psql -U postgres portal

migrate: ## Run Django migrations
	docker compose exec django python manage.py migrate

collectstatic: ## Collect static files
	docker compose exec django python manage.py collectstatic --noinput

createsuperuser: ## Create a superuser
	docker compose exec django python manage.py createsuperuser

backup-db: ## Backup database to backup.sql
	docker compose exec db pg_dump -U postgres portal > backup_$(shell date +%Y%m%d_%H%M%S).sql
	@echo "Database backed up to backup_$(shell date +%Y%m%d_%H%M%S).sql"

restore-db: ## Restore database from backup.sql (requires BACKUP_FILE variable)
ifndef BACKUP_FILE
	@echo "Error: BACKUP_FILE not specified"
	@echo "Usage: make restore-db BACKUP_FILE=backup_20240101_120000.sql"
else
	cat $(BACKUP_FILE) | docker compose exec -T db psql -U postgres portal
	@echo "Database restored from $(BACKUP_FILE)"
endif

backup-geoserver: ## Backup GeoServer data directory
	docker compose exec geoserver tar czf /backup_restore/geoserver_data_$(shell date +%Y%m%d_%H%M%S).tar.gz /geoserver_data/data
	@echo "GeoServer data backed up"

backup-media: ## Backup uploaded media files
	docker compose exec django tar czf /backup_restore/uploaded_$(shell date +%Y%m%d_%H%M%S).tar.gz /mnt/volumes/statics/uploaded
	@echo "Media files backed up"

backup-all: backup-db backup-geoserver backup-media ## Backup everything
	@echo "Full backup completed"

clean: ## Remove stopped containers and unused images
	docker compose down
	docker system prune -f

clean-all: ## Remove everything including volumes (⚠️ DELETES DATA!)
	@echo "⚠️  WARNING: This will delete all data!"
	@read -p "Are you sure? [y/N] " -n 1 -r; \
	echo; \
	if [[ $$REPLY =~ ^[Yy]$$ ]]; then \
		docker compose down -v; \
		docker system prune -af; \
	fi

update: ## Update to latest images
	docker compose pull
	docker compose build --no-cache
	docker compose up -d

test: ## Run tests
	docker compose exec django python manage.py test

check: ## Run Django system checks
	docker compose exec django python manage.py check

dev-setup: ## Setup development environment
	@if [ ! -f docker-compose.override.yml ]; then \
		cp docker-compose.override.yml.sample docker-compose.override.yml; \
		echo "✅ Created docker-compose.override.yml for development"; \
	else \
		echo "⚠️  docker-compose.override.yml already exists"; \
	fi

quick-start: ## Quick start (build and run)
	./quick-start.sh

rebuild: down build up ## Rebuild and restart all services

health: ## Check health of all services
	@echo "Checking service health..."
	@docker compose ps --format json | jq -r '.[] | "\(.Service): \(.Health)"'

version: ## Show version information
	@echo "GeoNode Version Information"
	@echo "============================"
	@echo "GeoNode: 5.0.1"
	@echo "GeoServer: 2.27.3"
	@echo "PostgreSQL: 16.6"
	@echo "Nginx: 1.27.3"
	@echo ""
	@docker compose exec django python -c "import geonode; print(f'Installed GeoNode: {geonode.__version__}')" 2>/dev/null || echo "GeoNode not running"
