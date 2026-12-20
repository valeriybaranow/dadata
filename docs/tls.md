# Сертификаты TLS

Для localhost Caddy выпускает сертификат от локального центра. Доверяйте
только сертификату своего окружения. Установка корневого сертификата
меняет хранилище доверия компьютера. Выберите команду для своей ОС.

## Linux

```console
docker cp $(docker compose ps -q php):/data/caddy/pki/authorities/local/root.crt /usr/local/share/ca-certificates/root.crt && sudo update-ca-certificates
```

## macOS

```console
docker cp $(docker compose ps -q php):/data/caddy/pki/authorities/local/root.crt /tmp/root.crt && sudo security add-trusted-cert -d -r trustRoot -k /Library/Keychains/System.keychain /tmp/root.crt
```

## Windows

```console
docker compose cp php:/data/caddy/pki/authorities/local/root.crt %TEMP%/root.crt && certutil -addstore -f "ROOT" %TEMP%/root.crt
```

Если Firefox использует отдельное хранилище, импортируйте root.crt в раздел
центров сертификации. После пересоздания тома Caddy проверьте, не сменился ли
корневой сертификат.

## Собственный сертификат

Можно создать сертификат через mkcert, подключить каталог с ключом в контейнер
только для чтения и указать пути в директиве tls через CADDY_SERVER_EXTRA_DIRECTIVES.
Не добавляйте закрытый ключ в Git. Перезапустите сервис php.

## Локальный HTTP

Для проверки без TLS согласуйте адреса приложения и Mercure.

```console
SERVER_NAME=http://localhost \
DEFAULT_URI=http://localhost \
CADDY_MERCURE_PUBLIC_URL=http://localhost/.well-known/mercure \
docker compose up --wait
```

Откройте http://localhost.

[Сборка проекта](setup.md) · [Полная исходная инструкция Symfony Docker](https://github.com/valeriybaranow/dadata/blob/89dbf2c13eb66638487687256d26a70e11b30056/docs/tls.md)
