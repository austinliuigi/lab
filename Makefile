export ROOT_DIR := $(shell pwd)
export APPDATA_DIR := $(ROOT_DIR)/appdata

.PHONY: test up down decrypt clean

test:
	echo $$ROOT_DIR
	echo $$APPDATA_DIR

up: decrypt
	docker compose up -d

down: decrypt
	docker compose down

decrypt:
	for enc in apps/*/.env.enc; do \
	  chmod 644 "$$(dirname "$$enc")/.env" 2> /dev/null; sops --input-type dotenv --output-type dotenv -d "$$enc" > "$$(dirname "$$enc")/.env" && chmod 444 "$$(dirname "$$enc")/.env"; \
	done

clean:
	find apps -maxdepth 2 -name ".env" -exec rm -f {} \;

check:
	docker compose pull --dry-run
