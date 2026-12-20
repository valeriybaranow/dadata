# Развёртывание на сервере

Это пример исходного шаблона для одного узла. Готовность адресного сервиса
к эксплуатации проверяется по [дорожной карте](roadmap.md).

Подготовьте сервер с Docker и Compose. Используйте учётную запись для
развёртывания. Направьте запись A домена на публичный IPv4 сервера.
Для IPv6 добавьте AAAA. Проверьте доступность портов 80 и 443.

![Пример сервера](digitalocean-droplet.png)

![Пример настройки DNS](digitalocean-dns.png)

Склонируйте репозиторий и перейдите в каталог приложения.

```console
git clone https://github.com/valeriybaranow/dadata.git
cd dadata
```

Задайте в окружении SERVER_NAME, APP_SECRET, CADDY_MERCURE_JWT_SECRET,
POSTGRES_DB, POSTGRES_USER, POSTGRES_PASSWORD, POSTGRES_VERSION и DATABASE_URL.
Замените демонстрационные значения. Проверьте резервную копию перед миграциями.
Используйте явный список файлов без compose.override.yaml.

```bash
docker compose -f compose.yaml -f compose.prod.yaml config --quiet
docker compose -f compose.yaml -f compose.prod.yaml build --pull --no-cache
docker compose -f compose.yaml -f compose.prod.yaml up --wait
docker compose -f compose.yaml -f compose.prod.yaml ps
```

Если TLS завершается на внешнем прокси, для внутреннего HTTP задайте
SERVER_NAME=:80. Закройте прямой доступ к внутреннему порту. При нескольких
узлах согласуйте хранение сертификатов и запуск миграций.

Переменные для процесса PHP можно передать через compose.prod.yaml.

```yaml

services:
  php:
    env_file:
      - .env.prod.local
    # ...
```

Параметр env_file сервиса задаёт окружение контейнера. Для подстановок
в сам файл Compose передайте --env-file при запуске Compose.

[Сборка проекта](setup.md) · [Полная исходная инструкция Symfony Docker](https://github.com/valeriybaranow/dadata/blob/89dbf2c13eb66638487687256d26a70e11b30056/docs/production.md)
