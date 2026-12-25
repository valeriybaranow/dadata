# Сервисы через Symfony Flex

В шаблоне Flex может обновлять Dockerfile и compose.yaml при установке пакета.
Устанавливайте зависимости в контейнере разработки.

```bash
docker compose exec php composer require symfony/orm-pack
git diff -- Dockerfile compose.yaml compose.override.yaml
```

В нашем проекте этот шаг уже выполнен. После изменения Dockerfile пересоберите
образ по [журналу](../setup.md).

| Пакет                              | Назначение в шаблоне  |
| ---------------------------------- | --------------------- |
| symfony/orm-pack                   | Doctrine и PostgreSQL |
| symfony/panther                    | Браузерные тесты      |
| blackfireio/blackfire-symfony-meta | Профилирование        |

[Сборка проекта](../setup.md) · [Полная исходная инструкция Symfony Docker](https://github.com/valeriybaranow/dadata/blob/89dbf2c13eb66638487687256d26a70e11b30056/docs/extra-services.md)
