.PHONY: help dev dev-backend dev-frontend test test-backend test-frontend lint lint-backend lint-frontend build prod-up prod-down clean

help:
	@echo "MedTrace AI - Development & Deployment Commands"
	@echo "  make dev            Run all local infrastructure services with Docker Compose"
	@echo "  make dev-backend    Run FastAPI development server with hot-reload"
	@echo "  make dev-frontend   Run Flutter Web local dev server"
	@echo "  make test           Run both backend and frontend test suites"
	@echo "  make test-backend   Run pytest test suite"
	@echo "  make test-frontend  Run flutter test suite"
	@echo "  make lint           Run ruff and flutter analyze"
	@echo "  make prod-up        Build and start production Docker Compose stack"
	@echo "  make prod-down      Stop and clean production Docker Compose stack"

dev:
	docker compose up -d postgres redis minio

dev-backend:
	cd backend && uvicorn app.main:create_app --factory --reload --port 8000

dev-frontend:
	cd frontend && flutter run -d chrome --dart-define=API_BASE_URL=http://localhost:8000

test: test-backend test-frontend

test-backend:
	pytest backend/tests -v

test-frontend:
	cd frontend && flutter test

lint: lint-backend lint-frontend

lint-backend:
	ruff check backend/app backend/tests
	ruff format --check backend/app backend/tests

lint-frontend:
	cd frontend && flutter analyze

prod-up:
	docker compose -f docker-compose.prod.yml up --build -d

prod-down:
	docker compose -f docker-compose.prod.yml down -v

clean:
	find . -type d -name "__pycache__" -exec rm -rf {} +
	find . -type d -name ".pytest_cache" -exec rm -rf {} +
	find . -type d -name ".ruff_cache" -exec rm -rf {} +
