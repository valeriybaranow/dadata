# Параметры сборки и запуска

Переменные SYMFONY_VERSION и STABILITY действуют при первом создании
приложения из пустого шаблона. В собранном проекте версии задаёт Composer.

## Выбор версии

Пример для Symfony 7.4 в Bash и Windows cmd соответственно.

```console
SYMFONY_VERSION=7.4.* docker compose up --wait
```

```console
set SYMFONY_VERSION=7.4.* && docker compose up --wait&set SYMFONY_VERSION=
```

Для старых версий шаблон предусматривает адаптер в скрипте запуска
и настройку worker в Caddyfile.

```diff
- composer require "php:>=$PHP_VERSION"
+ composer require "php:>=$PHP_VERSION" runtime/frankenphp-symfony
```

```diff
 worker {
 	file ./public/index.php
+	env APP_RUNTIME Runtime\FrankenPhpSymfony\Runtime
 	{$FRANKENPHP_WORKER_CONFIG}
 }
```

Пример запуска для Symfony 6.4.

```console
SYMFONY_VERSION=6.4.* docker compose up --wait
```

```console
set SYMFONY_VERSION=6.4.* && docker compose up --wait&set SYMFONY_VERSION=
```

## Экспериментальные версии

Используйте только в отдельном окружении разработки.

```console
STABILITY=dev docker compose up --wait
```

```console
set STABILITY=dev && docker compose up --wait&set STABILITY=
```

## Порты и домен

Если стандартные порты заняты, задайте HTTP, HTTPS и HTTP/3 вместе.

```console
HTTP_PORT=8000 HTTPS_PORT=4443 HTTP3_PORT=4443 docker compose up --wait
```

Пример изменения имени сайта Caddy.

```console
SERVER_NAME="app.localhost" docker compose up --wait
```

В приложении с локальными реквизитами передавайте оба файла окружения,
как в журнале сборки.

[Сборка проекта](setup.md) · [Полная исходная инструкция Symfony Docker](https://github.com/valeriybaranow/dadata/blob/89dbf2c13eb66638487687256d26a70e11b30056/docs/options.md)
