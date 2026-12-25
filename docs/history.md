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
Откройте <https://localhost> и подтвердите локальный сертификат для разработки.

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
правила для следующих диалогов, `README` и русские справки по шаблону.
Для этого шага достаточно файлов репозитория. Устанавливать пакеты не нужно.

```bash
for file in README.md AGENTS.md docs/{product,learning,roadmap,setup}.md; do
  test -s "$file" || exit 1
done
git diff --check
```

Ожидаемый результат — код 0 без сообщений об ошибках.

При проверке 18 документов найдены все 49 локальных ссылок и их цели.
Все 14 блоков Bash прошли проверку синтаксиса через `bash -n`. Проверка
наличия файлов и `git diff --check` завершились без ошибок. Внешние ссылки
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

## Шаг 6. Выбор Vue.js для фронтенда

Зафиксировали требования к интерфейсу и добавили практику в программу обучения.
На этом шаге зависимости не устанавливались. Проверка из корня проекта должна
вывести имена пяти файлов.

```bash
grep -lF 'Vue.js' README.md AGENTS.md docs/{product,learning,roadmap}.md
```

## Шаг 7. Оценка поиска без хранения коллекций

Из корня проекта в Bash запустили Python 3 со стандартной библиотекой.
Установок и ручных ответов не было. Изменён только журнал.
Проверили размер компактного JSON без сжатия и позицию десятого доступного
дома при случайном распределении доступных домов среди 10 000 кандидатов.

```bash
python3 - <<'PY'
import random,statistics,json,uuid
r=random.Random(42)
for n in [10000,100000,500000]:
 print(n,len(json.dumps([str(uuid.UUID(int=i)) for i in range(n)],separators=(',',':'))))
for count in [5000,1000,100,10]:
 a=sorted(sorted(r.sample(range(1,10001),count))[9] for _ in range(500))
 print(count,statistics.median(a),a[474])
PY
```

Ожидали линейный рост размера и более глубокий просмотр при редких совпадениях.
Получили 390001, 3900001 и 19500001 байт. Медианы позиции десятого дома
равны 19, 94, 954,5 и 9325,5. Это модель, скорость API и БД не измеряли.
На этапе 2 сравнить локальный поиск и временную коллекцию на сценарии пилота.

## Шаг 8. Локальный индекс и план разработки

Из корня проекта в Bash проверили состояние через `git status --short`.
Сохранили незавершённые изменения. Вручную обновили README.md, AGENTS.md,
docs/product.md и docs/roadmap.md. Клиенту не придётся вести состав серверных
коллекций. В docs/learning.md и docs/risks.md добавили учебные эксперименты,
проверки сбоев и изоляции. Ранние записи журнала описывают прежний план.

Установок и ручных ответов не было. Проверка документации с Python 3.14.4
и Git из корня проекта. Ожидали последовательные номера и существующие файлы.

```bash
git diff --check
python3 - <<'PY'
import re
from pathlib import Path
s = Path('docs/roadmap.md').read_text()
assert list(map(int, re.findall(r'^\| (\d+) \|', s, re.M))) == list(range(1, 16))
for name in 'README.md AGENTS.md docs/product.md docs/roadmap.md docs/learning.md docs/risks.md'.split():
    p = Path(name)
    for link in re.findall(r'\]\(([^)#]+)', p.read_text()):
        if '://' not in link:
            assert (p.parent / link).is_file(), link
print('Проверено 15 этапов и локальные пути')
PY
```

Проверка прошла. Все 15 этапов идут по порядку, локальные пути существуют,
Git не выявил ошибок пробелов. Код и инфраструктуру не запускали.

## Шаг 9. План и учебная библиотека

21.12.2026, корень проекта, Bash, `curl`, Python 3 и GNU sha256sum. Проверили
`git status --short`. Вручную добавили docs/plan.md, docs/study/README.md,
docs/study/01-connection.md и docs/study/fetch.sh. Обновили AGENTS.md, README.md,
docs/learning.md и docs/roadmap.md. Установок и интерактивных настроек не было.

При пробе `curl -fsSL https://raw.githubusercontent.com/symfony/symfony-docs/8.2/page_creation.rst -o /tmp/dadata-page.rst`
в песочнице не разрешилось имя хоста. Повтор с доступом к сети успешен.
Первый запуск загрузчика получил 404 для LICENSE. Проверили список файлов через
`curl -fsSL 'https://api.github.com/repos/symfony/symfony-docs/contents/?ref=8.2'`.
Исправили имя на LICENSE.md. Для повторной загрузки и проверки из корня проекта
выполнены команды ниже. Для чтения готовой копии загрузка не нужна.

```bash
bash docs/study/fetch.sh
(cd docs/study/symfony && sha256sum -c SHA256SUMS)
git diff --check
python3 - <<'PY'
from pathlib import Path
import re
rows = re.findall(r'^\| (\d+) .*?\| (\d+)\+(\d+) \|', Path('docs/plan.md').read_text(), re.M)
assert [int(r[0]) for r in rows] == list(range(1,16))
for n, target in [(4,(54,26)), (9,(190,80)), (15,(350,150))]:
    assert tuple(sum(int(r[i]) for r in rows[:n]) for i in (1,2)) == target
for p in map(Path, 'README.md docs/plan.md docs/learning.md docs/roadmap.md docs/study/README.md docs/study/01-connection.md'.split()):
    for link in re.findall(r'\]\(([^)#]+)', p.read_text()):
        if '://' not in link:
            assert (p.parent / link).is_file(), link
PY
```

Проверены девять глав и лицензия, локальные пути, 15 этапов и суммы по трём
рубежам. Все проверки прошли. Занятие и запуск приложения ещё впереди.

## Шаг 10. Оценка первого пилота и минимальной платной версии

21.12.2026. Из корня проекта в Bash проверили `git status --short`.
В docs/plan.md выделили части этапов 10–15 для первого платного подключения
в одном регионе. Уточнили порядок в docs/roadmap.md. Установок и ручных
ответов нет. Проверка расчёта в Python 3, часы пока плановые.

```bash
python3 - <<'PY'
from pathlib import Path
import re
s = Path('docs/plan.md').read_text()
rows = {i:(int(a),int(b)) for i,a,b in re.findall(r'^\| (П?\d+) \|.*? (\d+)\+(\d+) \|', s, re.M)}
def total(keys):
    return tuple(sum(rows[k][j] for k in keys) for j in (0,1))
base = list(map(str,range(1,16)))
paid = ['П'+str(i) for i in range(1,7)]
for i,k in enumerate(paid,10):
    assert all(x<=y for x,y in zip(rows[k], rows[str(i)]))
for keys,expected in [(base[:9],(190,80)),(base[:9]+paid,(254,106)),(base,(350,150))]:
    assert total(keys)==expected
    print(sum(expected),sum(expected)*13//10)
PY
git diff --check
```

Расчёт совпал с планом. Пилот 270/351 ч, платная версия 360/468 ч,
полная программа 500/650 ч без резерва и с ним. Проверка Git прошла.

## Шаг 11. Аудит перед прототипом

21.12.2026. Корень проекта, Bash. Установок и ручных ответов нет.
Сверили composer.json, composer.lock, symfony.lock, Dockerfile, Compose,
frankenphp/Caddyfile и .github/workflows/ci.yaml. Доступ к Docker из песочницы
был закрыт. Повторили диагностику с разрешённым доступом к сокету.

```bash
dc() { docker compose --env-file .env --env-file .env.local "$@"; }
dc ps --format '{{.Service}} {{.State}} {{.Health}}'
dc exec -T php php -v
dc exec -T php composer show --direct
dc exec -T php php bin/console debug:router
dc exec -T php php bin/console dbal:run-sql 'SHOW server_version'
dc exec -T php php bin/console dbal:run-sql 'SELECT 1'
dc ps -a --format '{{.Service}} {{.Image}} {{.State}} {{.Health}} {{.ExitCode}}'
dc exec -T php composer validate --no-check-publish
dc exec -T php php -m | grep -Ei 'pdo|pgsql|intl|zip|redis'
```

Ожидали 1. Оба запроса вернули SQLSTATE[08006], имя database не разрешалось.
Контейнер postgres:16-alpine остановлен с кодом 0. Для этого случая запустили
существующий контейнер. Том не пересоздавали.

```bash
dc start database
dc exec -T php php bin/console dbal:run-sql "SELECT 1 AS ok, current_setting('server_version') AS version"
dc ps -a --format '{{.Service}} {{.State}} {{.Health}}'
dc exec -T php php bin/console lint:container
python3 - <<'PY'
import json
def versions(path):
    return {p['name']: p['version'] for p in json.load(open(path))['packages']}
a = versions('composer.lock')
print(len(a), a == versions('vendor/composer/installed.json'))
PY
dc ps -a --format '{{.Service}} {{.State}} {{.Health}}'
dc exec -T php php bin/console dbal:run-sql 'SELECT 1'
dc exec -T php php bin/console lint:yaml config/
dc exec -T php php bin/console dbal:run-sql "SELECT count(*) AS tables FROM information_schema.tables WHERE table_schema='public'"
```

Получили 1, PostgreSQL 16.16, оба сервиса healthy. PHP 8.5.14, Xdebug 3.5.3,
FrameworkBundle 8.2.2, ORM 3.8.0, DBAL 4.6.0. Версии 48 пакетов совпали.
Проверки Composer, контейнера Symfony и восьми YAML прошли. В public нет таблиц,
есть только маршрут _preview_error. Mercure и Vulcain оставлены до отдельного
решения по очистке шаблона. Обновлены журнал, план и справочник.

## Шаг 12. Уровень учебных материалов

21.12.2026. Из корня проекта в Bash после `git status --short` уточнили AGENTS.md,
docs/plan.md, docs/learning.md и docs/study/README.md. Добавили senior.md и
vue.md в docs/study. Вводные материалы Symfony оставили для справки.
Путь components/dependency_injection/compilation.rst вернул 404. Проверили
дерево ветки и добавили реальные пути в docs/study/fetch.sh. Установок не было.

````bash
curl -fsSL 'https://api.github.com/repos/symfony/symfony-docs/git/trees/8.2?recursive=1' | python3 -c 'import json,sys; print([x["path"] for x in json.load(sys.stdin)["tree"] if "compil" in x["path"] or "http_kernel" in x["path"]][:20])'
(
cd docs/study/symfony
curl -fsSL https://raw.githubusercontent.com/symfony/symfony-docs/8.2/service_container/compiler_passes.rst -o compiler_passes.rst
curl -fsSL https://raw.githubusercontent.com/symfony/symfony-docs/8.2/components/http_kernel.rst -o http_kernel.rst
sha256sum -c SHA256SUMS && sha256sum LICENSE.md *.rst > SHA256SUMS
)
bash -n docs/study/fetch.sh
(cd docs/study/symfony && sha256sum -c SHA256SUMS)
git diff --check
python3 - <<'PY'
from pathlib import Path
import re, subprocess
for p in Path('docs/study').glob('*.md'):
    s=p.read_text()
    for link in re.findall(r'\]\(([^)#]+)', s):
        if '://' not in link:
            assert (p.parent / link).is_file(), link
    for js in re.findall(r'<script setup>\n(.*?)</script>|```js\n(.*?)```',s,re.S):
        subprocess.run(['node','--input-type=module','--check'], input=''.join(js),text=True,check=True)
PY
````

Проверены 11 глав, лицензия, синтаксис загрузчика, локальные пути и синтаксис
JavaScript в Node.js 24.22.1. Сборку Vue и опыты на стенде не проводили.

## Шаг 13. Очистка шаблона

21.12.2026. Из корня проекта в Bash проверили `git status --short`. На стенде
из шага 11 использовали существующий образ и vendor. Установок и ручных
ответов не было. Справку шаблона отделили от документов проекта.

```bash
mkdir -p docs/symfony-docker
mv docs/{agents,alpine,existing-project,extra-services,makefile,mysql,options,production,tls,troubleshooting,updating,xdebug}.md docs/digitalocean-*.png docs/symfony-docker/
```

Обновили README.md, ссылки и примеры справки. Из compose.yaml,
compose.override.yaml и compose.prod.yaml убрали настройки Mercure и публикацию
UDP. В frankenphp/Caddyfile убрали обработчики Mercure и Vulcain, оставили h1
и h2. В .github/workflows/ci.yaml заменили запрос к Mercure проверками
контейнера Symfony и подключения DBAL. Проверили конфигурацию.

```bash
dc() { docker compose --env-file .env --env-file .env.local "$@"; }
dc config --quiet
dc -f compose.yaml -f compose.prod.yaml config --quiet
dc exec -T php frankenphp validate --config /app/frankenphp/Caddyfile --adapter caddyfile
```

Первые две команды прошли. FrankenPHP сообщил no Mercure hub configured.
Убрали hot_reload из compose.override.yaml. Для проверки до пересоздания
переопределили оставшуюся в старом контейнере переменную. Команды применения
рассчитаны на уже собранный стенд с установленными зависимостями.

```bash
dc config --quiet
dc -f compose.yaml -f compose.prod.yaml config --quiet
dc exec -T -e FRANKENPHP_SITE_CONFIG= php frankenphp validate --config /app/frankenphp/Caddyfile --adapter caddyfile
test -s vendor/autoload.php
dc up -d --wait --no-deps --no-build --pull never php
dc ps --format '{{.Service}} {{.Health}} {{.Ports}}'
dc exec -T php php bin/console lint:container
dc exec -T php php bin/console dbal:run-sql 'SELECT 1'
dc exec -T php php bin/console lint:yaml .github/workflows/ci.yaml
port=$(dc port php 443 | head -1)
curl -ksS -o /dev/null -w 'HTTPS %{http_code}\n' "https://localhost:${port##*:}/.well-known/mercure"
git diff --check
python3 - <<'PY'
from pathlib import Path
import re
for p in [Path('README.md'),*Path('docs').rglob('*.md')]:
    for link in re.findall(r'\]\(([^)#]+)',p.read_text()):
        if '://' not in link:
            assert (p.parent/link).exists(), link
PY
```

Оба контейнера healthy. У PHP опубликованы только TCP 80 и 443. Проверки
FrankenPHP, Symfony, YAML и ссылок прошли. Получили 1 и ожидаемый HTTP 404
для удалённого маршрута. Проверка `curl` пропускает доверие к локальному
сертификату. Полный CI и сборку prod не запускали.

## Шаг 14. План практики CI/CD

Из корня проекта в Bash проверили `git status -sb` и `git diff --check`.
Зафиксировали конфигурацию шага 13 отдельно от учебных материалов.

```bash
git add -- .github/workflows/ci.yaml compose.override.yaml compose.prod.yaml compose.yaml frankenphp/Caddyfile
git commit -m "Убрать Mercure, Vulcain и HTTP/3 из шаблона и проверять Symfony и PostgreSQL в CI"
```

Получили 80d118c. Вручную дополнили docs/plan.md, docs/learning.md и
docs/roadmap.md. Установок нет. Проверки ветки, Runner и CD запланированы.
Проверка `git diff --check` прошла. Для фиксации и отправки из main:

```bash
git add -- docs/plan.md docs/learning.md docs/roadmap.md docs/setup.md
git commit -m "Добавить в план практику CI/CD, разбор сбоев и настройку Runner для Gitea Actions"
git push origin main
```

## 25.12.2026. Разделение запуска и журнала

В корне проекта выполнили `cp docs/setup.md docs/history.md`.
Сократили docs/setup.md до локального запуска. Обновили ссылки в README.md,
AGENTS.md, docs/learning.md, docs/plan.md, docs/roadmap.md и docs/study/01-connection.md.
Установок не было. Docker Compose 2.40.3 принял конфигурацию.

````bash
docker compose --env-file .env --env-file .env.local ps --services
docker compose --env-file .env --env-file .env.local config -q
sed -n '/^```bash$/,/^```$/p' docs/setup.md | grep -v '^```' | bash -n
git diff --check
````

После разрешения доступа к Docker в списке запущенных сервисов был только php.
Синтаксис Bash и пробелы проверены. Запуск и SELECT 1 не выполняли.

## 25.12.2026. Проверка страницы и маршрутов

В корне проекта проверили работающий контейнер и дополнили docs/setup.md.
Установок не было. Ключ -k использовали для локального сертификата.

```bash
docker compose --env-file .env --env-file .env.local exec -T php php bin/console debug:router
curl -ksS https://localhost/ -w '\n%{http_code}\n' | grep -E '<title>|^[0-9]{3}$' | head
git diff --check
```

Как и ожидалось для каркаса, доступен только _preview_error.
На / получили Welcome to Symfony! и HTTP 404. Проверка пробелов прошла.

## 25.12.2026. Шаблон локальных настроек

В корне добавили .env.local.example и заменили генерацию файла в docs/setup.md
на копирование и заполнение двух полей. Установок нет. Проверка через
/dev/stdin не прошла. Повторили с отдельным файлом, как при запуске.

```bash
f=$(mktemp)
sed 's/^POSTGRES_PASSWORD=$/POSTGRES_PASSWORD=test_only/' .env.local.example > "$f"
docker compose --env-file .env --env-file "$f" config --format json | python3 -c 'import json,sys;s=json.load(sys.stdin)["services"];assert s["database"]["environment"]["POSTGRES_PASSWORD"]=="test_only" and ":test_only@" in s["php"]["environment"]["DATABASE_URL"];print("OK")'
git diff --check
```

Получили OK. Compose 2.40.3 подставил один пароль в оба сервиса.

## 25.12.2026. Расширения PHP и библиотеки

В docs/setup.md уточнили установку по Dockerfile и frankenphp/docker-entrypoint.sh.
В корне проверили текущий контейнер без переустановки.

```bash
docker compose --env-file .env --env-file .env.local exec -T php php -m | grep -Ei 'apcu|intl|opcache|zip|pdo_pgsql|xdebug'
docker compose --env-file .env --env-file .env.local exec -T php composer check-platform-reqs --lock | tail -5
git diff --check
```

Все шесть расширений загружены. Composer показал success для PHP 8.5.14.

## 25.12.2026. Проверка платформы PHP в CI

[Запуск 50874372527](https://github.com/valeriybaranow/dadata/actions/runs/50874372527)
остановился при установке пакетов в Super-Linter slim v9.0.0.
В .github/workflows/ci.yaml только для Lint пропускаем требования php и ext-xml
и запуск Symfony после установки. Tests проверяет реальное окружение полностью.
Убрать исключения после обновления PHP и появления ext-xml в линтере.

Тест из корня в работающем контейнере. Подмена только в composer.json
не воспроизвела проблему. Для install понадобилась копия lock с platform-overrides.

```bash
docker compose --env-file .env --env-file .env.local exec -T php sh -ec 'd=$(mktemp -d);
cp composer.json composer.lock "$d";
cd "$d";
composer config --no-plugins platform.php 8.5.11;
composer config --no-plugins platform.ext-xml false;
php -r "chmod(\"composer.lock\",0644);";
sed -i "1a\\    \"platform-overrides\": {\"php\":\"8.5.11\",\"ext-xml\":false}," composer.lock;
if composer install --dry-run --no-plugins --no-scripts >log 2>&1;
then exit 1;
fi;
head -12 log;
grep -m2 "8.5.11\|ext-xml" log;
COMPOSER_IGNORE_PLATFORM_REQ=php,ext-xml composer install --dry-run --no-plugins --no-scripts >log 2>&1 || { tail log;
exit 1;
};
head -3 log;
cd /app;
composer check-platform-reqs'
python3 -c 'import yaml; yaml.safe_load(open(".github/workflows/ci.yaml"))'
git diff --check
```

До исключений получили обе ошибки. С исключениями пробная установка прошла.
В контейнере приложения PHP 8.5.14 и ext-xml прошли проверку.
Полный запуск GitHub Actions остаётся проверить.

## 25.12.2026. Перенос PHP-проверок в Tests

Предыдущий обход отменён. В .github/workflows/ci.yaml отключили четыре
PHP-проверки Super-Linter и перенесли их в контейнер приложения.
Из корня в Bash без ручных ответов выполнили следующие команды.

```bash
php_container=(docker compose --env-file .env --env-file .env.local exec -T -u 1000:1000 -e COMPOSER_HOME=/tmp/dadata-composer php)
"${php_container[@]}" composer require --dev phpstan/phpstan squizlabs/php_codesniffer vimeo/psalm --no-interaction --dry-run --no-progress
"${php_container[@]}" composer require --dev phpstan/phpstan squizlabs/php_codesniffer vimeo/psalm --no-interaction --no-scripts --no-progress
"${php_container[@]}" composer lint:php
"${php_container[@]}" vendor/bin/psalm --no-progress --show-info=true --no-cache
"${php_container[@]}" composer lint:php
"${php_container[@]}" php bin/console lint:container
python3 -c 'import yaml; yaml.safe_load(open(".github/workflows/ci.yaml"))'
git diff --check
```

Composer добавил 43 пакета разработки без обновления старых. Изменились
composer.json, composer.lock и symfony.lock. Добавили lint:php, phpstan.neon,
psalm.xml и команду в docs/setup.md. PHP_CodeSniffer 4.0.4 нашёл нарушения
PSR-12 в public/index.php и config/preload.php. Исправили пробелы.
По отчёту Psalm 7.52.0 уточнили тип контекста, сделали src/Kernel.php final
и явно обработали false от glob. Только для динамического require файлов
кеша подавили UnresolvableInclude. Для config/reference.php оставили проверку
синтаксиса, файл генерирует Symfony. PHPStan 2.4.1, Psalm, PSR-12, синтаксис,
Composer и lint:container прошли на PHP 8.5.14. Удалённый CI не запускали.

## 25.12.2026. Проверка установки PHP

В docs/setup.md перенесли проверки из диагностики в раздел запуска.
Убрали --lock, чтобы проверять установленные пакеты. Из корня без установки выполнили

```bash
docker compose exec -T php composer check-platform-reqs
docker compose exec -T php php -m
git diff --check
```

Все требования выполнены на PHP 8.5.14. Модули `xml` и `pdo_pgsql` загружены.

## 25.12.2026. Диагностика Super-Linter

В [запуске 51834047109](https://github.com/valeriybaranow/dadata/actions/runs/51834047109)
Prettier отметил compose.yaml. Из корня повторили проверку отдельными
утилитами во временном каталоге. Загрузка образа GHCR прерывалась с EOF.
В командах ниже d указывает на каталог инструментов. Нужны Prettier 3.9.8,
ShellCheck 0.11.0, shfmt 3.14.1, dotenv-linter 4.0.0 и Gitleaks 8.30.1.

```bash
docker pull ghcr.io/super-linter/super-linter:slim-v9.0.0
"$d/node_modules/.bin/prettier" -l $(git ls-files '*.yaml' '*.json')
"$d/shellcheck-v0.11.0/shellcheck" -f gcc docs/study/fetch.sh frankenphp/*.sh
"$d/dotenv-linter" check .env .env.dev .env.local.example
"$d/node_modules/.bin/prettier" --write compose.yaml compose.override.yaml
chmod +x docs/study/fetch.sh
"$d/shfmt" -w docs/study/fetch.sh
"$d/node_modules/.bin/prettier" --write 'config/**/*.yaml'
"$d/node_modules/.bin/prettier" --check $(git ls-files '*.yaml' '*.json')
docker compose exec -T php php bin/console lint:yaml config/
docker compose exec -T php php bin/console lint:container
git diff --check
```

В fetch.sh добавили -- перед именами файлов для sha256sum. В .env
отсортировали POSTGRES_*. В .prettierignore внесли генерируемую схему.
Проверки скриптов, переменных, JSON и YAML прошли. Сравнили вывод
`docker compose -p dadata config --no-path-resolution` с копией HEAD.
Различий нет. Symfony проверил 8 файлов и контейнер.

Gitleaks нашёл два учебных примера в testing.rst и messenger.rst.
В .gitleaksignore внесли отпечатки для относительных путей и /github/workspace.
Для проверки в чистой копии без локальных секретов выполнили

```bash
mkdir "$d/project"
git archive HEAD | tar x -C "$d/project"
cp .gitleaksignore "$d/project"
(cd "$d/project" && ../gitleaks dir --redact .)
```

Совпадений нет. При копировании строки 1050 в конец testing.rst во временной
копии сканер сообщил об одном совпадении. Полный CI остаётся проверить.

## 25.12.2026. Локальные проверки через Make

В корне добавили Makefile и раздел в docs/setup.md. GNU Make 4.4.1
запускает независимые цели с --keep-going, сохраняя общий код ошибки.
Из Bash без ручных ответов выполнили следующие команды.

```bash
make -n check
make check
make check-lint
git diff --check
```

Проверки PHP, YAML и контейнера Symfony прошли. HTTP вернул 308, Doctrine
получила 1. Docker прервал скачивание slim-v9.0.0 из GHCR с EOF.
При повторе Docker снова вернул 125. Общий запуск корректно завершился
с кодом 2. Подменой `docker` во временном PATH проверили передачу девяти
флагов и отсутствие .env.local и vendor в копии. Реальный запуск
Super-Linter остаётся проверить после загрузки образа.

## 25.12.2026. Учебные комментарии к Makefile

В корне с GNU Make 4.4.1 сохранили список команд до добавления комментариев.
В Makefile объяснили зависимости целей, команды Docker и работу Bash.
В docs/learning.md добавили упражнение. Установок не было.

```bash
make -n check > /tmp/dadata-check-before-comments.txt
# После добавления комментариев
make -n check | diff -u /tmp/dadata-check-before-comments.txt -
make -n check-db
make -n check-app | grep -c 'up -d --wait'
git diff --check
```

Список команд совпал. Для check-app получили один запуск up.
Docker при этой проверке не запускали.

## 25.12.2026. Запуск через make start

В Makefile добавили start с зависимостью up. Обновили docs/setup.md.
В корне проекта с GNU Make 4.4.1 и Compose 2.40.3 без установки выполнили

```bash
make -n start
diff <(make -n start) <(make -n up)
make start
docker compose --env-file .env --env-file .env.local ps --services --status running
curl -ksS -o /dev/null -w '%{http_code}\n' https://localhost/
git diff --check
```

Команды совпали. При повторном запуске php и database получили статус Healthy.
Страница / вернула ожидаемый HTTP 404. Маршрут пока не создан.

## 25.12.2026. Поддержка Makefile

В разделе «Запуск и тесты» файла AGENTS.md закрепили правило обновлять
Makefile и docs/setup.md вместе с кодом. Из корня выполнили `git diff --check`.
Ошибок нет. Команды проекта не менялись.

## 25.12.2026. Отступы в документации Symfony и Makefile

В корне воспроизвели 189 замечаний к копиям RST и 7 к Makefile.
Первый запрос архива ec-linux-amd64.tar.gz вернул 404. Уточнили имя в
GitHub Releases и распаковали EditorConfig Checker 4.0.2 во временный каталог.

```bash
d=$(mktemp -d)
curl -fsSL https://github.com/editorconfig-checker/editorconfig-checker/releases/download/v4.0.2/editorconfig-checker-linux-amd64.tar.gz | tar xz -C "$d"
"$d/editorconfig-checker" docs/study/symfony/*.rst
"$d/editorconfig-checker" $(git ls-files) Makefile
# После изменения .editorconfig и добавления check-docs
make check-docs
"$d/editorconfig-checker" $(git ls-files) Makefile
git diff --check
```

В .editorconfig сняли фиксированную ширину отступа только для копий RST.
Для Makefile задали табуляцию. В Makefile и docs/setup.md добавили check-docs.
Проверка отступов и сверка SHA256SUMS прошли.

## 25.12.2026. Учебный сценарий пилота

Из корня добавили docs/study/02-access.md по примеру из docs/product.md.
Связали задание с docs/study/README.md и docs/plan.md. Третий оператор
проверяет ограничение прав внутри дома. Установок нет. Проверили ссылки
и выполнили `git diff --check`. Практику пользователя оставили открытой.

В docs/study/02-access.md уточнили поле сортировки по замечанию пользователя.
Проверили формулировку командой `rg -n "Сортировка по номеру" docs/study`.

## 25.12.2026. Выбор React для тестовой CRM

По решению пользователя заменили Vue на React. Для сборки выбрали Vite.
Обновили AGENTS.md, README.md, docs/{product,setup,learning,roadmap,plan}.md
и docs/study/README.md. Вместо docs/study/vue.md подготовили docs/study/react.md.
Прежние записи журнала сохраняют историю решений.

Из корня без установки пакетов проверили ссылки и изменения.

```bash
rg -in 'vue' -g '*.md' -g '!history.md'
grep -n 'интерфейс-на-react' README.md docs/setup.md docs/study/react.md
git diff --check
```

В актуальных материалах упоминаний прежнего стека не осталось. Через Node.js
и парсер babel из Prettier 3.9.8 проверили синтаксис обоих вариантов JSX.
Локальный фильтр вернул две улицы для « ЛЕНИНА », одну для «Полевая»
и пустой список для пробела. Сборку и работу в браузере ещё не проверяли.

## 25.12.2026. Пять проверок документации и повторов кода

Из корня проверили рабочие версии файлов, включая новые документы React.
JSCPD нашёл 25 повторов только в генерируемых config/reference.php и
config/schema.json. В .github/linters/.jscpd.json исключили их, порог оставили
нулевым. В .github/linters/.codespellrc исключили оригиналы Symfony,
в .markdownlintignore и .prettierignore — их лицензию. Контрольные суммы
проверяет `make check-docs`. В .github/linters/.markdown-lint.yml сохранили
правила Super-Linter 9.0.0 и разрешили табуляцию в блоках `diff` и `makefile`.

В Markdown выровняли таблицы, оформили имена команд и ссылки. При проверке
Makefile обнаружили ошибку копирования удалённого файла до фиксации удаления.
Теперь check-lint пропускает отсутствующие пути. Проверили подготовку копии.

Для повторения отдельных проверок из Bash после добавления новых файлов
в Git можно установить инструменты во временный каталог. Пакеты приложения
не менялись. Настройки textlint взяли из исходников тега v9.0.0.

```bash
d=$(mktemp -d)
npm install --prefix "$d" --ignore-scripts --no-audit --no-fund prettier@3.9.8 markdownlint-cli@0.49.1 jscpd@5.3.0 textlint@15.8.0 textlint-rule-terminology@5.2.16 textlint-filter-rule-comments@1.3.0
python3 -m pip install --target "$d" codespell==2.4.3
curl -fsSL https://raw.githubusercontent.com/super-linter/super-linter/v9.0.0/TEMPLATES/.textlintrc -o "$d/.textlintrc"
export PATH="$d/node_modules/.bin:$PATH"
mapfile -d '' files < <(git ls-files -z)
mapfile -d '' md < <(git ls-files -z '*.md')
markdownlint -c .github/linters/.markdown-lint.yml "${md[@]}"
prettier --check "${md[@]}"
textlint -c "$d/.textlintrc" "${md[@]}"
PYTHONPATH="$d" "$d/bin/codespell" --config .github/linters/.codespellrc "${files[@]}"
jscpd --config .github/linters/.jscpd.json --reporters json --output "$d/out" "${files[@]}"
make check-docs
git diff --check
```

В отдельных временных каталогах проверки прошли. На контрольных файлах
линтеры обнаружили дублирование PHP, опечатку и ссылку без разметки.
Повторный запуск GitHub Actions пока не проверяли.

## 25.12.2026. Ссылка на лицензию учебных глав Symfony

В docs/study/README.md сохранили авторство и источник, добавили прямую
ссылку на условия CC BY-SA 3.0. Удалили docs/study/symfony/LICENSE.md,
его запись из SHA256SUMS и исключения в .prettierignore и .markdownlintignore.
Загрузчик docs/study/fetch.sh теперь получает только главы. Корневой
LICENSE оставили без изменений.

Из корня без установки выполнили проверку. Все 11 контрольных сумм совпали.

```bash
make check-docs
bash -n docs/study/fetch.sh
git diff --check
```

## 25.12.2026. Условия для собственного кода сервиса

В корне обновили LICENSE и указали `proprietary` в composer.json.
В THIRD_PARTY_NOTICES перенесли исходное уведомление MIT без правок
и добавили сведения о Symfony Docker из исходного `README.md`. Уточнили
README.md и docs/product.md. Для SDK решение отложено до подготовки пакета.
Зависимости и composer.lock не меняли.

В Bash без установки проверили исходные условия и метаданные.

```bash
git show 89dbf2c:README.md | grep -i -A4 license
git show HEAD:LICENSE | diff - <(sed -n '/^Copyright/,$p' THIRD_PARTY_NOTICES)
docker compose --env-file .env --env-file .env.local exec -T php composer validate --strict --no-check-publish
git diff --check
```

До фиксации изменений сравнение с исходным LICENSE не показало различий
в тексте MIT. Composer подтвердил корректность файла.

## 25.12.2026. Проверка терминологии в журнале

На коммите f4b9200 правило terminology отметило имя файла в строке 808.
Оформили `README.md` как код. Из корня повторили проверку всех файлов
Markdown с прежними инструментами и конфигурацией Super-Linter 9.0.0.
Для воспроизведения в новом временном каталоге выполните команды ниже.

```bash
d=$(mktemp -d)
npm install --prefix "$d" --ignore-scripts --no-audit --no-fund textlint@15.8.0 textlint-rule-terminology@5.2.16 textlint-filter-rule-comments@1.3.0
curl -fsSL https://codeload.github.com/super-linter/super-linter/tar.gz/refs/tags/v9.0.0 | tar xz -C "$d" --wildcards '*/TEMPLATES/.textlintrc'
"$d/node_modules/.bin/textlint" -c "$d/super-linter-9.0.0/TEMPLATES/.textlintrc" $(git ls-files '*.md')
git diff --check
```

После правки textlint 15.8.0 завершился без замечаний.

## 25.12.2026. Свободные порты в GitHub Actions

На машине выполнения задания Tests порт 443 был занят. В .github/workflows/ci.yaml
для этого задания задали HTTP_PORT и HTTPS_PORT равными нулю. Docker назначает
свободные порты. Адрес для генерации ссылок DEFAULT_URI задан отдельно, чтобы
в него не попал порт 0. Проверка HTTP извлекает номер порта из вывода Compose.

Из корня в Bash с Compose 2.40.3 запустили отдельный проект при занятых 80 и 443.
Использовали готовые образы и копию vendor. Команды для отдельной оболочки

```bash
set -e
d=$(mktemp -d)
git archive HEAD | tar -x -C "$d"
cp -a vendor "$d/"
cp .github/workflows/ci.yaml "$d/.github/workflows/"
cd "$d"
export COMPOSE_PROJECT_NAME="dadata-ci-$$" HTTP_PORT=0 HTTPS_PORT=0 DEFAULT_URI=https://localhost
trap 'docker compose down -v' EXIT
docker compose up --wait --no-build
docker compose port php 443
address=$(docker compose port php 80)
echo "$address"
curl --fail-with-body --show-error "http://localhost:${address##*:}/" -w '%{http_code}\n'
docker compose exec -T php composer lint:php > checks.log
docker compose exec -T php php bin/console lint:container
docker compose exec -T php php bin/console dbal:run-sql 'SELECT 1'
```

Оба сервиса готовы. HTTP на 32769 вернул 308, HTTPS опубликован на 32770.
Проверки PHP и контейнера Symfony прошли. PostgreSQL вернул 1. При выходе
удалены контейнеры и тома временного проекта. Запуск на GitHub ещё не проверен.
