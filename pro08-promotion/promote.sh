#!/usr/bin/env bash
source "$(dirname "$0")/../common.sh"
REPO=myapp-dev-local bash "$ROOT/pro02-publish/publish.sh" 1.2.0
tmp=$(mktemp -d)
trap 'rm -rf "$tmp"' EXIT
path=myapp/1.2.0/myapp-1.2.0.tar.gz
api -f -o "$tmp/dev" "$URL/myapp-dev-local/$path"
sum=$(sha "$tmp/dev")
code=$(api -T "$tmp/dev" -H "X-Checksum-Sha256: $sum" -o /dev/null -w '%{http_code}' "$URL/myapp-prod-local/$path")
[[ $code == 201 ]]
api -f -o "$tmp/prod" "$URL/myapp-prod-local/$path"
echo "dev  $sum"
echo "prod $(sha "$tmp/prod")"
cmp "$tmp/dev" "$tmp/prod"
