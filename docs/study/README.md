# Учебная библиотека

[Практика пилота на 25 минут](02-access.md) — права и страницы заявок.

- [Symfony senior](senior.md#symfony-82). Начать с изоляции двух запросов в одном worker.
- [PostgreSQL 16 senior](senior.md#postgresql-16). Планы, MVCC, массовая запись.
- [Инфраструктура](senior.md#инфраструктура). Бюджет соединений, диагностика, откат.
- [React с нуля](react.md). Компонент поиска, состояние, события и запросы.

Отметки ведём в [плане](../plan.md). [Проверка подключения](01-connection.md)
остаётся памяткой по диагностике. Вводные главы Symfony храним для справки.

## Локальные материалы Symfony

Снимок от 21.12.2026. Авторы — участники проекта Symfony Documentation.
[Оригиналы ветки 8.2](https://github.com/symfony/symfony-docs/tree/8.2)
сохранены без изменений по [CC BY-SA 3.0](https://creativecommons.org/licenses/by-sa/3.0/legalcode.en).
Это исходный текст reStructuredText на английском. Открывать в редакторе.
Внешние ссылки, включаемые фрагменты и изображения требуют сети.
Не заучивать главы целиком. Найти нужный механизм и проверить на примере проекта.

| Этап | Глава                                               | Что разобрать                                                  |
| ---- | --------------------------------------------------- | -------------------------------------------------------------- |
| 1    | [HttpKernel](symfony/http_kernel.rst)               | Ранний ответ, исключение, вложенный запрос                     |
| 1–3  | [Compiler Passes](symfony/compiler_passes.rst)      | Проверки графа зависимостей при сборке                         |
| 1    | [Контейнер сервисов](symfony/service_container.rst) | Кто создаёт объект подключения и как он попадает в конструктор |
| 1–3  | [Doctrine](symfony/doctrine.rst)                    | Разница между подключением, сущностью и миграцией              |
| 3–4  | [Тестирование](symfony/testing.rst)                 | Когда достаточно модульного теста и когда требуется ядро       |
| 4    | [Первая страница](symfony/page_creation.rst)        | Как маршрут приводит запрос к контроллеру CRM                  |
| 5    | [Консоль](symfony/console.rst)                      | Аргументы и код завершения команды импорта                     |
| 5, 8 | [Messenger](symfony/messenger.rst)                  | Доставка сообщения, повтор, очередь ошибок                     |
| 6    | [RateLimiter](symfony/rate_limiter.rst)             | Что ограничиваем при пакетных запросах                         |
| 6, 9 | [Деплой](symfony/deployment.rst)                    | Порядок подготовки версии и переключения                       |
| 7    | [HttpClient](symfony/http_client.rst)               | Как SDK обрабатывает ошибку ответа и таймаут                   |

## Дополнительное чтение в сети

- 1–3. [Сеть Compose](https://docs.docker.com/compose/how-tos/networking/)
  и [портал ФИАС](https://fias.nalog.ru/). Найти имя сервиса БД и источник адресных данных.
- 4. [Планы PostgreSQL 16](https://www.postgresql.org/docs/16/using-explain.html)
     и [React](https://react.dev/learn). Проследить поиск от ввода до SQL.
- 7–9. [Prometheus](https://prometheus.io/docs/introduction/overview/),
  [Grafana](https://grafana.com/docs/grafana/latest/) и
  [Caddy reverse_proxy](https://caddyserver.com/docs/caddyfile/directives/reverse_proxy).
  Разделить ошибки API и остановку очереди.
- 10–14. [Deployment](https://kubernetes.io/docs/concepts/workloads/controllers/deployment/),
  [HPA](https://kubernetes.io/docs/tasks/run-application/horizontal-pod-autoscale/)
  и [резервирование PostgreSQL](https://www.postgresql.org/docs/16/backup.html).
  Объяснить, как восстановить приложение и отдельно его данные.

Проверить локальные файлы из корня проекта командой
`(cd docs/study/symfony && sha256sum -c SHA256SUMS)`.
Для намеренного обновления выполнить `bash docs/study/fetch.sh`.
Ветка меняется. Команда заменяет главы и контрольные суммы. Проверить изменения перед коммитом.
