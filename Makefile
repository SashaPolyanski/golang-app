-include .env.local
export

export PROJECT_ROOT=$(CURDIR)

.PHONY: env-up env-down env-cleanup migrate-create migrate-up migrate-down migrate-action

env-up:
	docker compose up -d postgres

env-down:
	docker compose down

env-cleanup:
	@powershell -NoProfile -Command "$$ans = Read-Host 'Confirm cleanup? [y/N]'; if ($$ans -eq 'y') { docker compose down; if (Test-Path ./out/pgdata) { Remove-Item -Recurse -Force ./out/pgdata }; Write-Host 'Files deleted' } else { Write-Host 'Cleanup cancelled' }"

migrate-create:
ifndef seq
	$(error Передайте параметр, например: make migrate-create seq=init_db)
endif
	docker compose run --rm pg-migrate create -ext sql -dir /migrations -seq $(seq)

migrate-up:
	$(MAKE) migrate-action action=up

migrate-down:
	$(MAKE) migrate-action action="down 1"

migrate-action:
	docker compose run --rm pg-migrate \
		-path /migrations \
		-database postgres://$(POSTGRES_USER):$(POSTGRES_PASSWORD)@postgres:5432/$(POSTGRES_DB)?sslmode=disable \
		$(action)

env-port-forwarder:
	docker compose up -d port-forwarder
env-port-close:
	docker compose down port-forwarder