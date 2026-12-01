.PHONY: up down migrate-up migrate-down seed-exercises sqlc test-backend test-mobile lint check-all

export GOTOOLCHAIN := local
export DATABASE_URL ?= postgres://iron:iron_dev_secret@127.0.0.1:5433/iron?sslmode=disable
COMPOSE := docker compose -f infra/docker-compose.yml

up:
	$(COMPOSE) up -d --build

down:
	$(COMPOSE) down

migrate-up:
	cd backend && go run ./cmd/migrate up

migrate-down:
	cd backend && go run ./cmd/migrate down-all

seed-exercises:
	cd backend && go run ./cmd/seeder --source=auto

sqlc:
	cd backend && sqlc generate

test-backend:
	cd backend && go test -race -v ./...

test-mobile:
	cd mobile && dart run build_runner build --delete-conflicting-outputs && flutter test

lint:
	cd backend && go vet ./... && golangci-lint run ./...
	cd mobile && flutter analyze --fatal-infos

check-all: sqlc lint test-backend test-mobile
