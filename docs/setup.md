# Журнал сборки и изменений

Работайте из Bash. Понадобятся Git, Docker Compose от 2.17, OpenSSL и GNU sed
для повторения настройки шаблона. Выберите один из двух путей. Используйте
новый каталог и пустой том PostgreSQL. Смена пароля в файле не меняет пароль
уже созданной роли. Для существующей базы сохраните действующие настройки.

## Запуск готового проекта

После публикации каркаса в форке выполните следующие команды. При первом
запуске контейнер PHP установит зависимости по composer.lock.

```bash
git clone https://github.com/valeriybaranow/dadata.git
cd dadata
```

Перейдите к разделу [Запуск и проверка](#запуск-и-проверка).

## Шаг 1. Повторение сборки с исходного шаблона

Основа проекта — форк [Symfony Docker](https://github.com/dunglas/symfony-docker).
В исходном проекте установили ORM через Composer, настроили доступ к базе
и собрали контейнеры. Ниже приведён сценарий повторения этих действий.
Зависимости разрешаются заново, поэтому версии могут отличаться.

```bash
git clone https://github.com/valeriybaranow/dadata.git dadata-rebuild
cd dadata-rebuild
git switch -c rebuild 89dbf2c13eb66638487687256d26a70e11b30056
docker compose build --pull --no-cache
docker compose up --wait
docker compose exec php composer require symfony/orm-pack
```

При первом старте создаётся приложение Symfony. Flex добавляет Doctrine ORM,
миграции, сервис PostgreSQL и расширение pdo_pgsql в Dockerfile. Если Flex
предложит добавить конфигурацию Docker, подтвердите выбор.

Настройте PostgreSQL 16 и передайте строку подключения в PHP. Следующие команды
предназначены только для свежих файлов шаблона. Они воспроизводят ручные
правки .env и compose.yaml с демонстрационным паролем.

```bash
sed -i '/^DATABASE_URL=/d; /^POSTGRES_.*=/d' .env
cat >> .env <<'ENV'

POSTGRES_DB=dadata
POSTGRES_USER=dadata
POSTGRES_PASSWORD=ChangeMe
POSTGRES_VERSION=16
POSTGRES_CHARSET=utf8
DATABASE_URL="postgresql://${POSTGRES_USER}:${POSTGRES_PASSWORD}@database:5432/${POSTGRES_DB}?serverVersion=${POSTGRES_VERSION}&charset=${POSTGRES_CHARSET}"
ENV
sed -i -E '
  s|^      DATABASE_URL:.*|      DATABASE_URL: ${DATABASE_URL}|
  s/\$\{(POSTGRES_[A-Z]+):-[^}]*\}/${\1}/g
  s|^    image: postgres:.*|    image: postgres:${POSTGRES_VERSION}-alpine|
  s|database_data:/var/lib/postgresql(:rw)?$|database_data:/var/lib/postgresql/data:rw|
' compose.yaml
```

## Запуск и проверка

Для свежего шаблона уберите сгенерированный секрет из .env.dev до публикации.
Новый секрет создаётся ниже. В готовом проекте .env.dev уже очищен.

```bash
if [ -f .env.dev ]; then sed -i '/^APP_SECRET=/d' .env.dev; fi
```

В корне проекта один раз создайте локальные реквизиты. Compose читает оба
файла в заданном порядке. В существующем .env.local проверьте согласованность
POSTGRES_PASSWORD и DATABASE_URL. Не добавляйте этот файл в Git.

```bash
if [ ! -e .env.local ]; then
  (
    umask 077
    password=$(openssl rand -hex 24) || exit 1
    secret=$(openssl rand -hex 32) || exit 1
    cat > .env.local <<ENV
APP_SECRET=$secret
POSTGRES_PASSWORD=$password
DATABASE_URL="postgresql://dadata:$password@database:5432/dadata?serverVersion=16&charset=utf8"
ENV
  )
fi
docker compose --env-file .env --env-file .env.local build --pull --no-cache
docker compose --env-file .env --env-file .env.local up --wait
docker compose --env-file .env --env-file .env.local ps
docker compose --env-file .env --env-file .env.local exec php php bin/console dbal:run-sql 'SELECT 1'
```

Повторная сборка устанавливает драйвер PostgreSQL. Ожидается результат 1.
Откройте https://localhost и подтвердите локальный сертификат для разработки.

Остановка с сохранением тома базы данных.

```bash
docker compose --env-file .env --env-file .env.local down --remove-orphans
```

Повторный запуск из корня проекта.

```bash
docker compose --env-file .env --env-file .env.local up --wait
```

Проверены синтаксис Bash и подстановка параметров Compose на временных файлах.
Полный цикл с чистым томом в ходе подготовки инструкции не выполнялся.

## Шаг 2. Фиксация сценария работы

В [описании продукта](product.md) записали сценарий поиска зданий.
В AGENTS.md добавили правило вести журнал перед каждым коммитом.
Проверка из корня проекта завершается без вывода при наличии обоих файлов.

```bash
test -s AGENTS.md && test -s docs/product.md
```

## Шаг 3. Документация и план обучения

Разделили описание продукта, учебную программу и дорожную карту. Обновили
правила для следующих диалогов, README и русские справки по шаблону.
Для этого шага достаточно файлов репозитория. Устанавливать пакеты не нужно.

```bash
for file in README.md AGENTS.md docs/{product,learning,roadmap,setup}.md; do
  test -s "$file" || exit 1
done
git diff --check
```

Ожидаемый результат — код 0 без сообщений об ошибках.

При проверке 18 документов найдены все 49 локальных ссылок и их цели.
Все 14 блоков Bash прошли проверку синтаксиса через bash -n. Проверка
наличия файлов и git diff --check завершились без ошибок. Внешние ссылки
и запуск дополнительных вариантов шаблона не проверялись.

## Шаг 4. Подготовка первого коммита

Сохранили действующие POSTGRES_PASSWORD, DATABASE_URL и APP_SECRET в .env.local.
В .env оставили демонстрационные значения. Для этой установки используйте
оба --env-file при каждом запуске Compose, иначе контейнер получит пароль
из .env. В .gitignore добавили каталог .idea. Проверка перед публикацией
из корня проекта должна показать правило исключения для .env.local и .idea.

```bash
git check-ignore -v .env.local .idea/
docker compose --env-file .env --env-file .env.local config --quiet
git diff --cached --check
```

## Шаг 5. Проблемы и способы проверки

Собрали [риски продукта](risks.md) и связали их с этапами разработки.
Изменений в окружении нет. Проверка из корня проекта должна вывести десять
заголовков и ссылки из четырёх документов.

```bash
grep '^### ' docs/risks.md
grep -F 'risks.md' README.md AGENTS.md docs/product.md docs/roadmap.md
```
