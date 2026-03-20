.PHONY: up up-attached down logs logs-backend logs-frontend logs-ai reset-db migrate seed clean status

up:
	docker compose up --build -d

up-attached:
	docker compose up --build

down:
	docker compose down

logs:
	docker compose logs -f

logs-backend:
	docker compose logs -f backend

logs-frontend:
	docker compose logs -f frontend

logs-ai:
	docker compose logs -f ai

status:
	docker compose ps

reset-db:
	docker compose down -v
	docker compose up --build -d

migrate:
	docker compose exec backend npx prisma db push

seed:
	docker compose exec backend npx prisma db seed

clean:
	docker compose down -v --rmi local --remove-orphans
