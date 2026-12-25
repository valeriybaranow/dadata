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
   расширения APCu, intl, OPcache, zip, pdo_pgsql и Xdebug для разработки.
2. Если каталог `vendor/` отсутствует или пуст, [скрипт запуска](../frankenphp/docker-entrypoint.sh)
   выполнит `composer install`. Composer скачает Symfony, Doctrine и остальные
   библиотеки в `vendor/` по версиям из `composer.lock`.

Для повторного запуска начните с этого шага.

```bash
docker compose --env-file .env --env-file .env.local up -d --wait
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

**Фронтенд (Vue 3).** Интерфейс тестовой CRM ещё не создан.
Отдельного адреса и команды запуска фронтенда пока нет.
[Сценарий поиска заявок](product.md#интерфейс-на-vuejs) описан в концепции продукта.

## Обновление зависимостей после git pull

Если изменился `Dockerfile`, пересоберите образ и запустите сервисы.

```bash
docker compose --env-file .env --env-file .env.local up -d --build --wait
```

Если изменился `composer.lock`, установите библиотеки вручную.
При непустом `vendor/` автоматическая установка пропускается.

```bash
docker compose --env-file .env --env-file .env.local exec php composer install
```

## Проверки PHP

В запущенном контейнере выполните ту же команду, что и в GitHub Actions.
Если инструменты отсутствуют в `vendor/bin/`, сначала выполните `composer install` в контейнере.

```bash
docker compose --env-file .env --env-file .env.local exec -T php composer lint:php
```

## Диагностика

Первая команда показывает загруженные модули PHP. Вторая проверяет,
подходят ли версия PHP и расширения для пакетов из `composer.lock`.

```bash
docker compose --env-file .env --env-file .env.local exec -T php php -m
docker compose --env-file .env --env-file .env.local exec -T php composer check-platform-reqs --lock
```


Если запуск не удался, посмотрите последние сообщения обоих сервисов.

```bash
docker compose --env-file .env --env-file .env.local logs --tail=50 php database
```

## Остановка с сохранением данных

```bash
docker compose --env-file .env --env-file .env.local down
```
