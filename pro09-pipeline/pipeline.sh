#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")/.."
v=${1:?Укажите версию}
bash pro02-publish/publish.sh "$v"
bash pro03-deploy/deploy.sh
actual=$(cat pro03-deploy/deploy/VERSION)
if [[ $actual == "$v" ]]; then
  echo "В продуктиве версия $actual"
else
  echo "Ожидалась версия $v, получена $actual" >&2
  exit 1
fi
