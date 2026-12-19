# ДЗ № 2 · JFrog Artifactory

Инструменты промышленной разработки, ВШЭ. [Задания преподавателя](https://github.com/vladoky/artifactory-lab-students). Скрипты рассчитаны на отдельный учебный стенд.

| № | Решение | Что проверяется |
|---|---|---|
| 01 | [cleanup.sh](pro01-cleanup/cleanup.sh) | Из пяти версий остаются 1.0.3 и 1.0.4. Удаляются только каталоги версий myapp. |
| 02 | [publish.sh](pro02-publish/publish.sh) | Загрузка требует HTTP 201. После скачивания сверяется SHA-256. При неверном пароле код выхода 1. |
| 03 | [deploy.sh](pro03-deploy/deploy.sh) | Числовая сортировка версий, два развёртывания подряд, 1.1.0 и 1.1.1. |
| 04 | [check.sh](pro04-permissions/check.sh) | developer с правами чтения и публикации. Ожидаются PUT 201 и DELETE 403. |
| 05 | [check.sh](pro05-secrets/check.sh) | Проверка с переменной и без неё, запрос списка репозиториев через curl -n. |
| 06 | [check.sh](pro06-remote/check.sh) | Два замера JUnit 4.13.2 и запрос метаданных кэша. |
| 07 | [check.sh](pro07-virtual/check.sh) | Тот же JAR через myapp-all, ожидается HTTP 200. |
| 08 | [promote.sh](pro08-promotion/promote.sh) | Архив 1.2.0 копируется из dev в prod. Сравниваются хеши и содержимое. |
| 09 | [pipeline.sh](pro09-pipeline/pipeline.sh) | Развёрнутая версия должна совпадать с запрошенной. Для 9.9.9 нет релиза в releases.txt. |
| 10 | [publish.yml](pro10-ci/publish.yml) | При push в main собирается архив. Для публикации на общем стенде задаются ART_URL, ART_USER, ART_PASSWORD в GitHub Secrets. |

## Результаты на JFrog Artifactory OSS

[Запуск № 4 в GitHub Actions](https://github.com/irvych/artifactory-dz2/actions/runs/50488355706) · [Скрипт стенда](stand.sh) · [Рабочий workflow](.github/workflows/publish.yml)

На чистом стенде OSS использованы стандартные репозитории Maven. Временная копия скриптов подставляет libs-release-local вместо myapp-local, maven-remote вместо maven-central и libs-release вместо myapp-all. Исходные скрипты сохраняют имена из задания.

- **01–03.** Остались 1.0.3 и 1.0.4. Публикация вернула 201, неверный пароль дал 401 с кодом выхода 1. После добавления 1.1.1 деплой сменил 1.1.0 на 1.1.1.
- **04.** Автоматическое создание developer на стенде OSS не прошло. [Повторная проверка](https://github.com/irvych/artifactory-dz2/actions/runs/50488815489) также пропустила этот шаг. Для проверки вручную в Administration → User Management → Users создать developer. В Permissions добавить myapp-dev на myapp-local, дать developer только Read и Deploy/Cache. Затем выполнить `bash pro04-permissions/check.sh` с переменными ART_PASSWORD и DEV_PASSWORD. Коды 201 и 403 в таблице ожидаемые.
- **05.** Без ART_PASSWORD скрипт остановился. С переменной загрузка 1.2.0 прошла. Через .netrc получен список пяти репозиториев.
- **06–07.** JUnit 4.13.2 размером 384 581 байт загрузился за 0,376739 с и 0,007760 с. Каталог maven-remote-cache содержит JAR. Снимок ответа Storage API сохранён в артефакте junit-cache запуска № 4. Через virtual получен HTTP 200.
- **08.** Файл перенесён из libs-snapshot-local в libs-release-local. Обе суммы SHA-256 приведены ниже. Побайтовое сравнение прошло.
- **09.** Версия 1.3.0 развернулась, запрос 9.9.9 отклонён до загрузки.
- **10.** Workflow запущен коммитом в main. Архив собран. Общий сервер не задан, публикация проверялась на одноразовом стенде.

<details>
<summary>Вывод команд из запуска № 4</summary>

~~~text
Pro 01
Опубликовано myapp-1.0.0.tar.gz, HTTP 201, SHA-256 проверена
Опубликовано myapp-1.0.1.tar.gz, HTTP 201, SHA-256 проверена
Опубликовано myapp-1.0.2.tar.gz, HTTP 201, SHA-256 проверена
Опубликовано myapp-1.0.3.tar.gz, HTTP 201, SHA-256 проверена
Опубликовано myapp-1.0.4.tar.gz, HTTP 201, SHA-256 проверена
Удалено 1.0.0
Удалено 1.0.1
Удалено 1.0.2
Остались версии
1.0.3
1.0.4
Pro 02
Опубликовано myapp-1.1.0.tar.gz, HTTP 201, SHA-256 проверена
Ошибка публикации HTTP 401
Код выхода с неверным паролем 1
Pro 03
Последняя версия 1.1.0
Развёрнута версия 1.1.0
Опубликовано myapp-1.1.1.tar.gz, HTTP 201, SHA-256 проверена
Последняя версия 1.1.1
Развёрнута версия 1.1.1
Pro 04
Проверка пропущена. См. пояснение выше.
Pro 05
./pro02-publish/publish.sh: line 3: ART_PASSWORD: Задайте переменную ART_PASSWORD
Опубликовано myapp-1.2.0.tar.gz, HTTP 201, SHA-256 проверена
{"key":"libs-release-local","type":"LOCAL"}
{"key":"libs-snapshot-local","type":"LOCAL"}
{"key":"maven-remote","type":"REMOTE"}
{"key":"libs-release","type":"VIRTUAL"}
{"key":"libs-snapshot","type":"VIRTUAL"}
Pro 06
Загрузка 1 — HTTP 200, 0.376739 с, 384581 байт
Загрузка 2 — HTTP 200, 0.007760 с, 384581 байт
{
  "repo": "maven-remote-cache",
  "path": "/junit/junit/4.13.2/junit-4.13.2.jar",
  "size": "384581",
  "checksums": {
    "sha1": "8ac9e16d933b6fb43bc7f576336b8f4d7eb5ba12",
    "md5": "d98a9a02a99a9acd22d7653cbcc1f31f",
    "sha256": "8e495b634469d64fb8acfa3495a065cbacc8a0fff55ce1e31007be4c16dc57d3"
  }
}
Pro 07
libs-release HTTP 200
Pro 08
Опубликовано myapp-1.2.0.tar.gz, HTTP 201, SHA-256 проверена
dev  0fd0f68b08165652706822af692ab291888fd7f39cba8eebd170a836382df794
prod 0fd0f68b08165652706822af692ab291888fd7f39cba8eebd170a836382df794
Pro 09
Опубликовано myapp-1.3.0.tar.gz, HTTP 201, SHA-256 проверена
Последняя версия 1.3.0
Развёрнута версия 1.3.0
В продуктиве версия 1.3.0
Ошибка публикации. Нет исходников или версии 9.9.9 в списке релизов
Неизвестная версия отклонена
~~~

</details>

## Ответы

**04.** Учётной записи CI достаточно читать и добавлять файлы. При ошибке сборки или утечке токена старые релизы сохранятся, и можно будет откатиться.

**05.** В publish.sh используется `PASSWORD="${ART_PASSWORD:?Задайте переменную ART_PASSWORD}"`. В CI я выбрал секреты GitHub Actions. Пароль передаётся только шагу публикации, меняется без коммита и не остаётся в домашнем каталоге. Для проверки .netrc создаётся временный HOME с правами файла 600.

**06.** В local мы сами загружаем свои сборки. Remote запрашивает файл у внешнего источника и сохраняет копию. Время повторного запроса зависит от нагрузки, поэтому наличие файла дополнительно проверяется через API хранилища.

**07.** При одинаковом пути в этом virtual сначала ищется локальная копия. Внешняя зависимость с именем внутреннего пакета может подменить его при неправильной настройке. Помимо приоритета local стоит исключить внутренние пространства имён из remote и фиксировать версии.

**08.** При повторной сборке могут измениться зависимости, инструменты или время внутри архива. Копирование проверенного файла и сравнение SHA-256 подтверждают, что в prod попала протестированная сборка.

**10.** CI получает конкретный коммит на чистой машине и записывает результат каждого шага. Локально могут остаться незакоммиченные изменения и старые файлы. Для строгой воспроизводимости также нужно фиксировать версии образа и инструментов.

## Ручной запуск

[Журнал GitHub Actions](https://github.com/irvych/artifactory-dz2/actions). Таблица описывает критерии проверки. Реальные коды, время и суммы выводятся при запуске. Для pro06 дерево в интерфейсе открывается через Artifacts → maven-central → junit → junit → 4.13.2.

Для ручного запуска нужен чистый Artifactory с пустым myapp-local, Bash, curl, jq, GNU tar и coreutils. Не запускайте очистку на рабочем сервере. Задайте учётные данные в терминале.

```bash
read -rsp 'Admin password: ' ART_PASSWORD
read -rsp 'Developer password: ' DEV_PASSWORD
export ART_PASSWORD DEV_PASSWORD
export ART_URL=http://localhost:8081/artifactory
bash setup.sh
bash run.sh 2>&1 | tee results.txt
```

Если управление репозиториями через API недоступно в редакции OSS, создайте их в Administration → Repositories по конфигурации setup.sh. Три локальных myapp имеют тип Generic. В Maven virtual myapp-all входят maven-local и maven-central. Для developer создайте разрешение myapp-dev на myapp-local с правами Read и Deploy/Cache. После ручной настройки запустите run.sh без setup.sh.
