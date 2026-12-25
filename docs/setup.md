# Локальный запуск адресного сервиса

Понадобятся Bash, Docker с Compose 2.17 или новее и OpenSSL.
Запустите Docker и освободите порты 80 и 443.
PHP и PostgreSQL работают в контейнерах.

## Первый запуск

Если проект уже скачан, перейдите в его корень. Иначе скачайте проект через Git.

```bash
git clone https://github.com/valeriybaranow/dadata.git
cd dadata
```

Если `.env.local` уже есть, переходите к [запуску](#запуск-и-проверка).
Для новой установки скопируйте [шаблон](../.env.local.example) и создайте два случайных значения.

```bash
cp -n .env.local.example .env.local
openssl rand -hex 32
openssl rand -hex 32
```

Откройте `.env.local` в редакторе. Вставьте первую строку после `APP_SECRET=`,
вторую после `POSTGRES_PASSWORD=`. Сохраните файл. Пароль в `DATABASE_URL`
подставится автоматически.

Если база уже создана, укажите её действующий пароль. Изменение файла
не меняет пароль в PostgreSQL.

## Запуск и проверка

PHP и Composer устанавливать на компьютер не нужно. При первом запуске
понадобится интернет.

1. Docker соберёт образ PHP по [Dockerfile](../Dockerfile). В него входят Composer,
   расширения APCu, intl, OPcache, `zip`, pdo_pgsql и Xdebug для разработки.
2. Если каталог `vendor/` отсутствует или пуст, [скрипт запуска](../frankenphp/docker-entrypoint.sh)
   выполнит `composer install`. Composer скачает Symfony, Doctrine и остальные
   библиотеки в `vendor/` по версиям из `composer.lock`.

Для первого и повторного запуска с GNU Make выполните команду из корня проекта.

```bash
make start
```

Когда команда завершится, откройте [https://localhost/](https://localhost/).
Если GNU Make не установлен, используйте ту же команду Docker Compose напрямую.

```bash
docker compose --env-file .env --env-file .env.local up -d --wait
```

### Проверка установки PHP и библиотек

После запуска выполните обе команды из корня проекта. Сразу после `exec -T`
идёт имя сервиса `php`, затем команда внутри контейнера.

```bash
docker compose exec -T php composer check-platform-reqs
docker compose exec -T php php -m
```

- `composer check-platform-reqs` сверяет версию PHP и расширения с требованиями
  установленных пакетов из `vendor/`. Для каждого требования ожидается `success`.
- `php -m` показывает загруженные модули. Найдите в списке `xml` для Symfony
  и `pdo_pgsql` для подключения к PostgreSQL.

### Проверка подключения к базе

```bash
docker compose --env-file .env --env-file .env.local exec php php bin/console dbal:run-sql 'SELECT 1'
```

Запрос должен вернуть `1`. Это подтверждает подключение Symfony к PostgreSQL.

## Где посмотреть проект

Откройте [https://localhost/](https://localhost/) на компьютере, где запущен Docker.
Браузер может предупредить о локальном сертификате.

**Бэкенд (Symfony 8.2).** На главной странице в режиме разработки вы увидите
`Welcome to Symfony!` со статусом HTTP 404. Это ожидаемо. Symfony работает,
но маршрут `/` ещё не создан. Адресного API пока нет.

Код бэкенда находится в [src/](../src/), точка входа — [public/index.php](../public/index.php).
Чтобы посмотреть доступные маршруты, выполните команду из корня проекта.

```bash
docker compose --env-file .env --env-file .env.local exec -T php php bin/console debug:router
```

Сейчас в списке только служебный маршрут `_preview_error`.

**Фронтенд (React).** Интерфейс тестовой CRM ещё не создан.
Отдельного адреса и команды запуска фронтенда пока нет.
[Сценарий поиска заявок](product.md#интерфейс-на-react) описан в концепции продукта.

## Обновление зависимостей после `git pull`

Если изменился `Dockerfile`, пересоберите образ и запустите сервисы.

```bash
docker compose --env-file .env --env-file .env.local up -d --build --wait
```

Если изменился `composer.lock`, установите библиотеки вручную.
При непустом `vendor/` автоматическая установка пропускается.

```bash
docker compose --env-file .env --env-file .env.local exec php composer install
```

## Все проверки одной командой

После настройки `.env.local` выполните в корне проекта

```bash
make check
```

Понадобятся GNU Make, Git, `tar` и `curl`. Make запускает сервисы и оставляет
их работать. При ошибке остальные независимые проверки продолжаются.
Если хотя бы одна проверка не прошла, команда завершится с ошибкой.

| Команда              | Что проверяет                                                    |
| -------------------- | ---------------------------------------------------------------- |
| `make check-app`     | Все проверки приложения без Super-Linter                         |
| `make check-php`     | Composer, синтаксис PHP, PSR-12, PHPStan и Psalm                 |
| `make check-symfony` | YAML и контейнер сервисов Symfony                                |
| `make check-http`    | Доступность HTTP, включая перенаправление на HTTPS               |
| `make check-db`      | Запрос `SELECT 1` через Doctrine                                 |
| `make check-docs`    | Сверка копий документации Symfony с SHA256SUMS через `sha256sum` |
| `make check-lint`    | Super-Linter с настройками проверок из GitHub Actions            |

При первом запуске Super-Linter Docker скачает образ из GHCR.
Проверяются рабочие версии отслеживаемых файлов. Чтобы включить новый файл,
добавьте его в Git. Локальные секреты из `.env.local` в копию не попадают.

## Проверки PHP

В запущенном контейнере выполните ту же команду, что и в GitHub Actions.
Если инструменты отсутствуют в `vendor/bin/`, сначала выполните `composer install` в контейнере.

```bash
docker compose --env-file .env --env-file .env.local exec -T php composer lint:php
```

## Диагностика

Если запуск не удался, посмотрите последние сообщения обоих сервисов.

```bash
docker compose --env-file .env --env-file .env.local logs --tail=50 php database
```

## Остановка с сохранением данных

```bash
docker compose --env-file .env --env-file .env.local down
```
