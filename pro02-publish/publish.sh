#!/usr/bin/env bash
set -euo pipefail
PASSWORD="${ART_PASSWORD:?Задайте переменную ART_PASSWORD}"
source "$(dirname "$0")/../common.sh"
cd "$ROOT/pro02-publish"
v=${1:?Укажите версию}
if ! grep -Fxq -- "$v" releases.txt || [[ ! -f myapp/main.py ]]; then
  echo "Ошибка публикации. Нет исходников или версии $v в списке релизов" >&2
  exit 1
fi
tmp=$(mktemp -d)
trap 'rm -rf "$tmp"' EXIT
cp -r myapp "$tmp/"
echo "$v" > "$tmp/myapp/VERSION"
file="myapp-$v.tar.gz"
tar -czf "$tmp/$file" -C "$tmp/myapp" .
sum=$(sha "$tmp/$file")
target="$URL/${REPO:-myapp-local}/myapp/$v/$file"
code=$(api -o /dev/null -w '%{http_code}' -H "X-Checksum-Sha256: $sum" -T "$tmp/$file" "$target")
if [[ $code != 201 ]]; then
  echo "Ошибка публикации HTTP $code" >&2
  exit 1
fi
api -f -o "$tmp/download" "$target"
[[ $(sha "$tmp/download") == "$sum" ]] || { echo "SHA-256 не совпал"; exit 1; }
echo "Опубликовано $file, HTTP $code, SHA-256 проверена"
