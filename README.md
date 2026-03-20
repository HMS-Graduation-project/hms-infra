# HMS - Hospital Management System

Multi-service architecture for the HMS graduation project. This repository
orchestrates all HMS services (backend, frontend, AI, and infrastructure) via
Docker Compose behind a single Nginx reverse proxy.

## Prerequisites

- [Docker](https://docs.docker.com/get-docker/) (v24+ recommended)
- [Docker Compose](https://docs.docker.com/compose/install/) (v2+ -- included with Docker Desktop)
- GNU Make (optional, for shortcut commands)

## Repository Layout

All HMS repositories must live under the **same parent directory**:

```
hms/
  hms-infra/        <-- you are here
  hms-backend/
  hms-frontend/
  hms-ai/
```

## Quick Start

```bash
# 1. Clone all repos into the same parent directory
git clone <infra-repo-url>   hms-infra
git clone <backend-repo-url> hms-backend
git clone <frontend-repo-url> hms-frontend
git clone <ai-repo-url>      hms-ai

# 2. Enter the infra directory
cd hms-infra

# 3. Create your environment file
cp .env.example .env    # edit values if needed

# 4. Build and start all services
make up                 # or: docker compose up --build -d

# 5. Open the application
#    http://localhost
```

## Service URLs

| Service              | URL                        | Notes                      |
| -------------------- | -------------------------- | -------------------------- |
| Frontend             | http://localhost            | Main application UI        |
| Backend API          | http://localhost/api        | REST API via Nginx proxy   |
| Swagger Docs         | http://localhost/api/docs   | Interactive API docs       |
| RabbitMQ Management  | http://localhost:15672      | Default: guest / guest     |

## Architecture

```
                         +----------+
           :80           |  Nginx   |
  User ──────────────>   | (reverse |
                         |  proxy)  |
                         +----+-----+
                              |
                 +------------+------------+
                 |                         |
            /api |                     /   |
                 v                         v
          +-----------+            +-----------+
          |  Backend  |            | Frontend  |
          |  :3000    |            |  :5173    |
          +-----+-----+            +-----------+
                |
       +--------+--------+-----------+
       |        |        |           |
       v        v        v           v
  +--------+ +-----+ +--------+ +------+
  |Postgres| |Redis| |RabbitMQ| |  AI  |
  | :5432  | |:6379| | :5672  | | :8000|
  +--------+ +-----+ +--------+ +------+
                                (internal
                                  only)
```

- **Nginx** -- Reverse proxy; routes `/` to Frontend and `/api` to Backend.
- **Backend** -- NestJS REST API (port 3000). Connects to Postgres, Redis, RabbitMQ, and the AI service.
- **Frontend** -- React/Vite dev server (port 5173). Accessed through Nginx.
- **AI** -- Python ML/NLP service (port 8000). Internal only -- NOT exposed through Nginx.
- **PostgreSQL** -- Primary relational database (port 5432).
- **Redis** -- Caching and session store (port 6379).
- **RabbitMQ** -- Message broker with management UI (ports 5672 / 15672).

## Make Targets

| Command            | Description                                        |
| ------------------ | -------------------------------------------------- |
| `make up`          | Build and start all services in detached mode      |
| `make up-attached` | Build and start all services in foreground          |
| `make down`        | Stop all services                                  |
| `make logs`        | Tail logs from all services                        |
| `make logs-backend`| Tail backend logs only                             |
| `make logs-frontend`| Tail frontend logs only                           |
| `make logs-ai`     | Tail AI service logs only                          |
| `make status`      | Show running containers and their status           |
| `make reset-db`    | Destroy volumes and rebuild (full database reset)  |
| `make migrate`     | Run Prisma migrations against the database         |
| `make seed`        | Seed the database with initial data                |
| `make clean`       | Remove containers, volumes, and locally-built images|

## Default Credentials

| Account       | Email                | Password   |
| ------------- | -------------------- | ---------- |
| Admin         | admin@example.com    | admin123   |

> **Warning:** Change these credentials before deploying to any non-local environment.
> Update the values in your `.env` file.

## Environment Variables

All configuration is managed through the `.env` file. See `.env.example` for the
full list of variables with sensible defaults. Key variables:

| Variable            | Default                                        | Description                  |
| ------------------- | ---------------------------------------------- | ---------------------------- |
| `POSTGRES_USER`     | hms                                            | PostgreSQL username          |
| `POSTGRES_PASSWORD` | hms_password                                   | PostgreSQL password          |
| `POSTGRES_DB`       | hms                                            | PostgreSQL database name     |
| `DATABASE_URL`      | postgresql://hms:hms_password@postgres:5432/hms| Prisma connection string     |
| `JWT_SECRET`        | super-secret-jwt-key-change-in-production      | JWT signing secret           |
| `JWT_EXPIRATION`    | 15m                                            | JWT token lifetime           |
| `REDIS_URL`         | redis://redis:6379                             | Redis connection string      |
| `RABBITMQ_URL`      | amqp://guest:guest@rabbitmq:5672               | RabbitMQ connection string   |
| `AI_SERVICE_URL`    | http://ai:8000                                 | Internal AI service endpoint |
| `VITE_API_BASE_URL` | /api                                           | Frontend API base path       |

## Troubleshooting

### Port conflicts

If a port is already in use on your host machine, either stop the conflicting
service or change the host-side port mapping in `docker-compose.yml`. Common
conflicts:

- **80** -- Another web server (Apache, IIS, other Nginx)
- **5432** -- Local PostgreSQL installation
- **6379** -- Local Redis installation
- **5672 / 15672** -- Local RabbitMQ installation

### Force rebuild all images

```bash
docker compose build --no-cache
docker compose up -d
```

### Reset the database

```bash
make reset-db
# This removes all volumes (including postgres_data) and rebuilds from scratch.
```

### View logs for a specific service

```bash
docker compose logs -f <service-name>
# Example: docker compose logs -f backend
```

### Remove everything (nuclear option)

```bash
make clean
# Removes containers, volumes, networks, and locally-built images.
```

### Container keeps restarting

Check the logs for the failing container:

```bash
docker compose logs <service-name>
```

Common causes:
- Missing environment variables -- ensure `.env` exists and is complete.
- Dependency not ready -- healthchecks should handle this, but network issues can cause delays.
- Build error -- run `docker compose build <service-name>` to see build output.
