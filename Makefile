.PHONY: help backend-build backend-up backend-down backend-restart backend-logs backend-ps backend-shell backend-db-shell backend-composer backend-keygen backend-migrate backend-seed backend-fresh-seed backend-serve backend-test mobile-install mobile-start mobile-start-clear mobile-typecheck

help:
	@echo "Monorepo commands:"
	@echo "  make backend-up            # Start backend docker stack"
	@echo "  make backend-serve         # Run laravel serve in web container"
	@echo "  make backend-shell         # Open shell in backend web container"
	@echo "  make backend-fresh-seed    # Fresh migrate + seed"
	@echo "  make mobile-install        # Install mobile dependencies"
	@echo "  make mobile-start          # Start Expo"
	@echo "  make mobile-start-clear    # Start Expo with cache reset"

backend-build:
	$(MAKE) -C apps/backend build

backend-up:
	$(MAKE) -C apps/backend up

backend-down:
	$(MAKE) -C apps/backend down

backend-restart:
	$(MAKE) -C apps/backend restart

backend-logs:
	$(MAKE) -C apps/backend logs

backend-ps:
	$(MAKE) -C apps/backend ps

backend-shell:
	$(MAKE) -C apps/backend dexec_web

backend-db-shell:
	$(MAKE) -C apps/backend dexec_db

backend-composer:
	$(MAKE) -C apps/backend composer-install

backend-keygen:
	$(MAKE) -C apps/backend keygen

backend-migrate:
	$(MAKE) -C apps/backend migrate

backend-seed:
	$(MAKE) -C apps/backend seed

backend-fresh-seed:
	$(MAKE) -C apps/backend migrate-fresh-seed

backend-serve:
	$(MAKE) -C apps/backend serve

backend-test:
	docker compose --env-file apps/backend/.env -f apps/backend/docker-compose.yml exec web php vendor/phpunit/phpunit/phpunit --testdox

mobile-install:
	npm --prefix apps/mobile install

mobile-start:
	npm --prefix apps/mobile run start

mobile-start-clear:
	npx expo start -c --project-dir apps/mobile

mobile-typecheck:
	npm --prefix apps/mobile run typecheck
