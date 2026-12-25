# Обновление шаблона

Сохраните текущие изменения и создайте отдельную ветку. Проверьте исходный
код [template-sync](https://github.com/coopTilleuls/template-sync) перед запуском.

```bash
git switch -c update-symfony-docker
curl -fsSL https://raw.githubusercontent.com/coopTilleuls/template-sync/main/template-sync.sh -o /tmp/template-sync.sh
less /tmp/template-sync.sh
```

После проверки выполните в корне проекта

```bash
sh /tmp/template-sync.sh https://github.com/dunglas/symfony-docker
git status
```

Если перенос остановился на конфликте, разрешите его, добавьте исправленные
файлы через `git add` и выполните `git cherry-pick --continue`. Проверьте,
что сохранились настройки PostgreSQL и русская документация.

[Сборка проекта](../setup.md) · [Полная исходная инструкция Symfony Docker](https://github.com/valeriybaranow/dadata/blob/89dbf2c13eb66638487687256d26a70e11b30056/docs/updating.md)
