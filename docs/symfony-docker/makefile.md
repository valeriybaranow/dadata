# Команды через Makefile

Для основной сборки достаточно Docker Compose. При желании сохраните
повторяющиеся команды в Makefile в корне репозитория. На хосте потребуется
GNU Make. Если запускаете make внутри контейнера, добавьте пакет в образ.

```diff
 	gettext \
 	git \
+	make \
```

Пример для готового проекта с .env.local. Перед командами целей ставьте
символ табуляции.

```makefile
DC = docker compose --env-file .env --env-file .env.local
PHP = $(DC) exec php
.PHONY: build up start down logs sh bash composer vendor sf cc test
build:
	$(DC) build --pull --no-cache
up:
	$(DC) up --wait
start: build
	$(DC) up --wait
down:
	$(DC) down --remove-orphans
logs:
	$(DC) logs -f
sh:
	$(PHP) sh
bash:
	$(PHP) bash
composer:
	$(PHP) composer $(c)
vendor:
	$(PHP) composer install
sf:
	$(PHP) php bin/console $(c)
cc:
	$(PHP) php bin/console cache:clear
test:
	$(PHP) php bin/phpunit $(c)
```

Для вызова команды используйте `make sf c=about`. Проверить раскрытие цели
без запуска можно через `make -n start`. Цель test требует PHPUnit.
Для добавления цели укажите её в .PHONY и запишите команду с табуляцией.
Настройка .editorconfig для табуляции

```.editorconfig

[Makefile]
indent_style = tab

```

[Сборка проекта](../setup.md) · [Полная исходная инструкция Symfony Docker](https://github.com/valeriybaranow/dadata/blob/89dbf2c13eb66638487687256d26a70e11b30056/docs/makefile.md)
