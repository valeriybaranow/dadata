# Образ на основе Alpine Linux

Проект использует Debian. Для отдельного эксперимента с Alpine замените
базовый образ в Dockerfile и проверьте все системные зависимости.
Пакеты Debian и команды apt нельзя переносить в Alpine без изменений.

```diff
-FROM dunglas/frankenphp:1-php8.5 AS frankenphp_upstream
+FROM dunglas/frankenphp:1-php8.5-alpine AS frankenphp_upstream

-SHELL ["/bin/bash", "-euxo", "pipefail", "-c"]
+SHELL ["/bin/ash", "-eux", "-o", "pipefail", "-c"]

-# hadolint ignore=DL3008
-RUN <<-EOF
-	apt-get update
-	apt-get install -y --no-install-recommends \
-		file \
-		git
+# hadolint ignore=DL3018
+RUN <<-EOF
+	apk add --no-cache \
+		file \
+		git
 	install-php-extensions \

-# hadolint ignore=DL3008,SC3054,DL4006
-RUN <<-'EOF'
-	apt-get update
-	apt-get install -y --no-install-recommends libtree
+# hadolint ignore=DL3018,SC3054,DL4006
+RUN <<-'EOF'
+	apk add --no-cache libtree
 	mkdir -p /tmp/libs
-	BINARIES=(frankenphp php file)
-	for target in $(printf '%s\n' "${BINARIES[@]}" | xargs -I{} which {}) \
+	BINARIES="frankenphp php file"
+	for target in $(printf '%s\n' $BINARIES | xargs -I{} which {}) \

-		libtree -pv "$target" 2>/dev/null | grep -oP '(?:── )\K/\S+(?= \[)' | while IFS= read -r lib; do
+		libtree -pv "$target" 2>/dev/null | sed -n 's/.*── \(\/[^ ]*\) \[.*/\1/p' | while IFS= read -r lib; do

-	rm -rf /var/lib/apt/lists/*

-FROM debian:13-slim AS frankenphp_prod
+FROM alpine:3 AS frankenphp_prod

-SHELL ["/bin/bash", "-euxo", "pipefail", "-c"]
+SHELL ["/bin/ash", "-eux", "-o", "pipefail", "-c"]

-COPY --from=frankenphp_prod_builder /usr/lib/file/magic.mgc /usr/lib/file/magic.mgc
+COPY --from=frankenphp_prod_builder /usr/share/misc/magic.mgc /usr/share/misc/magic.mgc
```

Соберите образ заново и проверьте список расширений командой
`docker compose run --rm php php -m`. Для проекта нужен pdo_pgsql.

[Сборка проекта](../setup.md) · [Полная исходная инструкция Symfony Docker](https://github.com/valeriybaranow/dadata/blob/89dbf2c13eb66638487687256d26a70e11b30056/docs/alpine.md)
