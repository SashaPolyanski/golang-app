-include .env.local
export

export PROJECT_ROOT=$(shell pwd)

.PHONY: env-up env-down

env-up:
	docker compose up -d postgres

env-down:
	docker compose down postgres

env-cleanup:
	@powershell -NoProfile -Command "$$ans = Read-Host 'Confirm cleanup? [y/N]'; if ($$ans -eq 'y') { docker compose down; if (Test-Path ./out/pgdata) { Remove-Item -Recurse -Force ./out/pgdata }; Write-Host 'Files deleted' } else { Write-Host 'Cleanup cancelled' }"