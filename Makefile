.PHONY: install test lint dev-backend dev-frontend frontend-check compose
install:
	python3 -m venv .venv && .venv/bin/pip install -e 'backend[dev]'
	cd frontend && npm install
test:
	.venv/bin/pytest backend/tests -q
lint:
	.venv/bin/ruff check backend
	.venv/bin/ruff format --check backend
dev-backend:
	cd backend && ../.venv/bin/uvicorn app.main:app --reload --port 8000
dev-frontend:
	cd frontend && npm run dev
frontend-check:
	cd frontend && npm run typecheck && npm run build
compose:
	docker compose up --build
