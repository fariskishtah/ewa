up:
	docker compose up -d --build

down:
	docker compose down

logs:
	docker compose logs -f api worker web

restart:
	docker compose restart api worker web

seed-admin:
	docker compose exec -T api python -m scripts.seed_admin

seed-demo:
	docker compose exec -T api python -m scripts.seed_demo

login:
	curl -s -X POST http://localhost:8000/auth/login \
		-H "Content-Type: application/json" \
		-d '{"email":"admin@example.com","password":"Admin1234!"}' | python3 -m json.tool

summary:
	TOKEN=$$(curl -s -X POST http://localhost:8000/auth/login \
		-H "Content-Type: application/json" \
		-d '{"email":"admin@example.com","password":"Admin1234!"}' | python3 -c 'import sys,json; print(json.load(sys.stdin)["access_token"])'); \
	curl -s http://localhost:8000/dashboard/summary \
		-H "Authorization: Bearer $$TOKEN" | python3 -m json.tool

metrics:
	curl -s http://localhost:8000/metrics | grep ewa_

web:
	open http://localhost:3000/dashboard

definitions:
	open http://localhost:3000/definitions

trigger:
	open http://localhost:3000/trigger

approvals:
	open http://localhost:3000/approvals

runs:
	open http://localhost:3000/runs

audit:
	open http://localhost:3000/audit

open-all:
	open http://localhost:3000/dashboard
	open http://localhost:3000/definitions
	open http://localhost:3000/trigger
	open http://localhost:3000/approvals
	open http://localhost:3000/runs
	open http://localhost:3000/audit

demo:
	$(MAKE) up
	$(MAKE) seed-admin
	$(MAKE) seed-demo
	$(MAKE) open-all

docs:
	open README.md

smoke:
	docker compose exec -T api python -m scripts.smoke_check
