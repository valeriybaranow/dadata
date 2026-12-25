# Отладка PHP с Xdebug

В Dev Container выберите Debug PHP в панели отладки Visual Studio Code.
В обычном окружении разработки пошаговый режим включается отдельно.
Для Linux и macOS выполните

```console
XDEBUG_MODE=develop,debug docker compose up --wait
```

Для Windows cmd выполните

```console
set XDEBUG_MODE=develop,debug&& docker compose up --wait&set XDEBUG_MODE=
```

## PhpStorm

Создайте сервер symfony и сопоставьте корень проекта с /app. Включите
прослушивание отладочных подключений, поставьте точку останова и откройте
страницу с параметром `XDEBUG_SESSION=PHPSTORM`. Пример для консоли внутри PHP-контейнера

```bash
XDEBUG_SESSION=1 PHP_IDE_CONFIG="serverName=symfony" php bin/console about
```

## Visual Studio Code

Установите расширение PHP Debug и задайте в launch.json сопоставление
`"pathMappings": {"/app": "${workspaceFolder}"}`. Запустите прослушивание Xdebug.

## Проверка

```console
$ docker compose exec php php --version

PHP ...
    with Xdebug v3.x.x ...
```

Если остановки нет, проверьте XDEBUG_MODE, сопоставление путей и доступность
host.docker.internal из контейнера. После отладки верните исходный режим.

[Сборка проекта](../setup.md) · [Полная исходная инструкция Symfony Docker](https://github.com/valeriybaranow/dadata/blob/89dbf2c13eb66638487687256d26a70e11b30056/docs/xdebug.md)
