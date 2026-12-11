PHP_TAG=php/$(VERSION)
GRPC_LATEST_URL=https://pecl.php.net/rest/r/grpc/latest.txt
DOCKERFILE_GRPC_VERSION=$(shell sed -n 's/^ARG GRPC_VERSION=//p' php/Dockerfile-php-grpc | head -1)

.PHONY: grpc-latest
grpc-latest:
	@V=$$(curl -fsSL "$(GRPC_LATEST_URL)") || { echo "ERROR: failed to fetch latest grpc version from $(GRPC_LATEST_URL)" >&2; exit 1; }; \
	V=$$(printf '%s' "$$V" | tr -d '[:space:]'); \
	if [ -z "$$V" ]; then \
		echo "ERROR: empty response from $(GRPC_LATEST_URL)" >&2; \
		exit 1; \
	fi; \
	echo "$$V"

.PHONY: grpc-version-check
grpc-version-check:
	@PINNED=$(DOCKERFILE_GRPC_VERSION); \
	LATEST=$$(curl -fsSL "$(GRPC_LATEST_URL)" | tr -d '[:space:]' || true); \
	if [ -z "$$PINNED" ]; then \
		echo "ERROR: could not read ARG GRPC_VERSION from php/Dockerfile-php-grpc" >&2; \
		exit 1; \
	fi; \
	if [ -z "$$LATEST" ]; then \
		echo "ERROR: failed to fetch latest grpc version from $(GRPC_LATEST_URL)" >&2; \
		exit 1; \
	fi; \
	if [ "$$LATEST" = "$$PINNED" ]; then \
		echo "up to date ($$PINNED)"; \
	else \
		echo "newer available: $$LATEST (Dockerfile pins $$PINNED)"; \
	fi

.PHONY: php-tag
php-tag:
	@if [ -z "$(VERSION)" ]; then \
		echo "Usage: make php-tag VERSION=x.y.z[-latest]"; \
		exit 1; \
	fi
	@git tag -d $(PHP_TAG)-fpm 2>/dev/null || true
	@git tag -a $(PHP_TAG)-fpm -m"$(PHP_TAG)-fpm"
	@git push -f origin $(PHP_TAG)-fpm
	@echo "Pushed tag: $(PHP_TAG)-fpm"
