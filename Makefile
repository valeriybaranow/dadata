# Из корня проекта выполните make start для запуска или make check для проверок.
# Слева от двоеточия пишем цель, справа — её зависимости.
# Команды под целью начинаются с табуляции.

# Compose читает файлы по порядку. Значения из .env.local уточняют настройки .env.
COMPOSE = docker compose --env-file .env --env-file .env.local
# $(COMPOSE) раскрывается в команду выше. exec запускает команду в сервисе php.
# Флаг -T отключает псевдотерминал, чтобы команда работала и в CI.
PHP = $(COMPOSE) exec -T php
# Версия образа из лога GitHub Actions. При обновлении Super-Linter сверяем тег.
SUPER_LINTER = ghcr.io/super-linter/super-linter:slim-v9.0.0

# Эти цели выполняются даже при наличии одноимённого файла или каталога.
.PHONY: check check-app check-php check-symfony check-http check-db check-docs check-lint up start

# $(MAKE) запускает вложенный Make. С --keep-going сбой одной проверки
# не мешает независимым проверкам, но итоговый код возврата будет ненулевым.
check:
	$(MAKE) --keep-going check-app check-docs check-lint

# У этой цели нет собственных команд. Make выполнит её четыре зависимости.
check-app: check-php check-symfony check-http check-db

# Цель start вызывает up без запуска проверок. Так команда Compose хранится в одном месте.
start: up

# -d оставляет сервисы в фоне. --wait ждёт запуска, а для сервисов
# с healthcheck ещё и успешной проверки готовности.
up:
	$(COMPOSE) up -d --wait

# Общая зависимость up выполнится один раз за запуск make check-app.
# Отдельная команда make check-db тоже сначала поднимет сервисы.
check-php check-symfony check-http check-db: up

# Состав проверок задаёт scripts.lint:php в composer.json.
# Здесь запускаются Composer, проверка синтаксиса PHP, PHPCS, PHPStan и Psalm.
check-php:
	$(PHP) composer lint:php

# Сначала проверяем синтаксис YAML, затем совместимость типов
# аргументов, которые Symfony передаёт сервисам при внедрении зависимостей.
check-symfony:
	$(PHP) php bin/console lint:yaml config/
	$(PHP) php bin/console lint:container

# Compose сообщает адрес и порт на хосте. В выражении $${port##*:}
# оболочка удаляет всё до последнего двоеточия. Из 0.0.0.0:8080 останется 8080.
# Make передаёт $$ в оболочку как один $. Префикс @ скрывает саму команду.
# Ответ 308 подтверждает перенаправление на HTTPS. curl не следует за ним.
check-http:
	@port=$$($(COMPOSE) port php 80) && \
	curl --fail-with-body --silent --show-error --output /dev/null \
		--write-out 'HTTP %{http_code}\n' "http://localhost:$${port##*:}/"

# SELECT 1 проверяет соединение Symfony с PostgreSQL через Doctrine.
# Запрос работает даже в пустой базе, поскольку не обращается к таблицам.
check-db:
	$(PHP) php bin/console dbal:run-sql 'SELECT 1'

# Пути в SHA256SUMS заданы относительно каталога копий Symfony.
# Любое изменение файла меняет его контрольную сумму.
check-docs:
	cd docs/study/symfony && sha256sum -c SHA256SUMS

# Для этой цели выбираем Bash. Сочетание -e и pipefail останавливает
# проверку при ошибке даже в начале конвейера. Обратная косая черта
# объединяет строки в одну команду оболочки, поэтому tmp и trap сохраняются.
#
# 1. mktemp создаёт каталог. trap удаляет его при выходе из оболочки.
# 2. Git перечисляет отслеживаемые пути, tar копирует текущие версии файлов.
#    Флаги -z и --null сохраняют границы имён с пробелами и переводами строк.
#    В копию не попадают неотслеживаемые .env.local, vendor и кеш.
# 3. sed преобразует флаги VALIDATE_* из CI в строки вида ИМЯ=значение.
#    Docker читает их из стандартного ввода через --env-file /dev/stdin.
# 4. Линтер обходит копию без истории Git. Путь внутри контейнера совпадает
#    с GitHub Actions, чтобы совпадали и пути в исключениях Gitleaks.
check-lint: SHELL := /bin/bash
check-lint:
	@set -eo pipefail; \
	tmp=$$(mktemp -d); \
	trap 'rm -rf "$$tmp"' EXIT; \
	git ls-files -z | while IFS= read -r -d '' file; do \
		if [[ -f "$$file" ]]; then printf '%s\0' "$$file"; fi; \
	done | tar --null -T - -cf - | tar -xf - -C "$$tmp"; \
	sed -nE 's/^ +(VALIDATE_[A-Z_]+): (true|false)$$/\1=\2/p' .github/workflows/ci.yaml | \
	docker run --rm --env-file /dev/stdin -e RUN_LOCAL=true -e USE_FIND_ALGORITHM=true \
		-e DEFAULT_WORKSPACE=/github/workspace -v "$$tmp:/github/workspace" $(SUPER_LINTER)
