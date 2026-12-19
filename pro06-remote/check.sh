#!/usr/bin/env bash
source "$(dirname "$0")/../common.sh"
jar=junit/junit/4.13.2/junit-4.13.2.jar
for i in 1 2; do
  api -f -o /dev/null -w "Загрузка $i — HTTP %{http_code}, %{time_total} с, %{size_download} байт\n" "$URL/maven-central/$jar"
done
api -f "$URL/api/storage/maven-central-cache/$jar" | jq '{repo,path,size,checksums}'
