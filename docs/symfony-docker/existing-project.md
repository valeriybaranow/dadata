# Подключение Docker к существующему приложению

Работайте в отдельной ветке с сохранёнными изменениями. Из каталога
шаблона экспортируйте его в каталог приложения, проверив возможные совпадения файлов.

```console
git archive --format=tar HEAD | tar -xC ../my-existing-project/
```

Другой вариант копирования из родительского каталога затрагивает скрытые
файлы. Исключите .git и локальные настройки перед копированием.

```console
cp -Rp symfony-docker/. my-existing-project/
```

В каталоге приложения разрешите рецепты Docker.

```console
composer config --json extra.symfony.docker 'true'
```

Для Symfony до 7.4 в исходном шаблоне дополнительно подключали адаптер
и меняли секцию worker в frankenphp/Caddyfile.

```console
composer require runtime/frankenphp-symfony
```

```diff
 worker {
 	file ./public/index.php
+	env APP_RUNTIME Runtime\FrankenPhpSymfony\Runtime
 	{$FRANKENPHP_WORKER_CONFIG}
 }
```

При повторной установке рецептов возможна перезапись локальных настроек.
Только в отдельной копии с сохранённым symfony.lock проверьте изменения.

```console
rm symfony.lock
composer recipes:install --force --verbose
```

```console
git diff
```

Соберите и запустите окружение.

```console
docker compose build --pull --no-cache
```

```console
docker compose up --wait
```

[Сборка проекта](../setup.md) · [Полная исходная инструкция Symfony Docker](https://github.com/valeriybaranow/dadata/blob/89dbf2c13eb66638487687256d26a70e11b30056/docs/existing-project.md)
