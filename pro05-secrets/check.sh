#!/usr/bin/env bash
source "$(dirname "$0")/../common.sh"
if env -u ART_PASSWORD bash "$ROOT/pro02-publish/publish.sh" 1.2.0; then exit 1; fi
bash "$ROOT/pro02-publish/publish.sh" 1.2.0
# Изолированный HOME сохраняет существующий ~/.netrc пользователя.
export HOME=$(mktemp -d)
trap 'rm -rf "$HOME"' EXIT
umask 077
host=${URL#*://}
host=${host%%/*}
printf 'machine %s login %s password "%s"\n' "${host%%:*}" "${ART_USER:-admin}" "$ART_PASSWORD" > "$HOME/.netrc"
chmod 600 "$HOME/.netrc"
curl -fsS -n "$URL/api/repositories" | jq -c '.[] | {key,type}'
