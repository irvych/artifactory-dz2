#!/usr/bin/env bash
source "$(dirname "$0")/../common.sh"
: "${DEV_PASSWORD:?Задайте DEV_PASSWORD}"
target="$URL/myapp-local/developer-test/test.txt"
dev() { ART_USER=developer ART_PASSWORD="$DEV_PASSWORD" api -o /dev/null -w '%{http_code}' "$@" "$target"; }
put=$(printf 'test\n' | dev -T -)
echo "developer PUT $put"
[[ $put == 201 ]]
del=$(dev -X DELETE)
echo "developer DELETE $del"
api -f -X DELETE -o /dev/null "$target"
[[ $del == 403 ]]
