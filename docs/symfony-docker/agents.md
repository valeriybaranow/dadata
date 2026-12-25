# Агенты разработки в Dev Container

Правила работы над продуктом находятся в [AGENTS.md](../../AGENTS.md).
Здесь приведены варианты настройки среды исходного шаблона.

Нужны Docker и редактор с поддержкой Dev Containers. Измените
.devcontainer/devcontainer.json и пересоберите контейнер через
Dev Containers: Rebuild Container в Visual Studio Code.

## OpenCode

Проверьте установочный скрипт перед включением автоматической установки.

```jsonc
{
  "postCreateCommand": "curl -fsSL https://opencode.ai/install | bash",
  "customizations": {
    "vscode": {
      "extensions": [
        "sst-dev.opencode",
        "symfony.language-tools",
        "bmewburn.vscode-intelephense-client",
        "xdebug.php-debug",
      ],
    },
  },
}
```

После пересборки запустите opencode. Для локальной модели запустите
Ollama на хосте и укажите в настройках провайдера адрес

```console
http://host.docker.internal:11434
```

Для LM Studio используйте <http://host.docker.internal:1234>. Для удалённой
модели настройте ключ по [инструкции провайдера](https://opencode.ai/docs/providers/).
Учитывайте передачу данных за пределы компьютера.

## Claude Code

Вариант конфигурации контейнера с Node.js и расширением редактора.

```jsonc
{
  "features": {
    "ghcr.io/devcontainers/features/node:1": {},
    "ghcr.io/devcontainers-extra/features/claude-code:2": {},
  },
  "customizations": {
    "vscode": {
      "extensions": [
        "anthropic.claude-code",
        "symfony.language-tools",
        "bmewburn.vscode-intelephense-client",
        "xdebug.php-debug",
      ],
    },
  },
}
```

## Языковой сервер Symfony

Пример настройки OpenCode и проверки из командной строки.

```json
{
  "$schema": "https://opencode.ai/config.json",
  "lsp": {
    "symfony": {
      "command": ["symfony-lsp"],
      "extensions": [".php", ".twig", ".yaml", ".yml", ".xml"]
    }
  }
}
```

```console
symfony-lsp check --format=json src/ templates/
```

## Ограничение сети

В исходной инструкции есть необязательный сценарий с iptables, ipset
и dnsmasq. Он требует изменения образа и права NET_ADMIN. Используйте
изолированный контейнер. Проверьте доступ к Docker DNS, хосту, GitHub,
реестрам зависимостей и выбранному провайдеру. Сетевой фильтр допускает
локальные соединения и не гарантирует изоляции файлов.

При блокировке нужного домена проверьте список разрешённых адресов
и перезапустите контейнер. Если запуск прерывается, проверьте журналы
postStartCommand и права скрипта. Без Visual Studio Code используйте терминал
редактора с поддержкой Dev Containers.

[Сборка проекта](../setup.md) · [Полная исходная инструкция Symfony Docker](https://github.com/valeriybaranow/dadata/blob/89dbf2c13eb66638487687256d26a70e11b30056/docs/agents.md)
