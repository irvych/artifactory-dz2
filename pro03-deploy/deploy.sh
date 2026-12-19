#!/usr/bin/env bash
source "$(dirname "$0")/../common.sh"
cd "$ROOT/pro03-deploy"
latest=$(versions | tail -n 1)
[[ -n $latest ]] || { echo "Нет версий"; exit 1; }
echo "Последняя версия $latest"
tmp=$(mktemp -d)
trap 'rm -rf "$tmp"' EXIT
api -f -o "$tmp/app.tar.gz" "$URL/myapp-local/myapp/$latest/myapp-$latest.tar.gz"
mkdir "$tmp/out"
tar -xzf "$tmp/app.tar.gz" -C "$tmp/out" ./VERSION ./main.py
[[ $(cat "$tmp/out/VERSION") == "$latest" ]]
rm -rf deploy
mv "$tmp/out" deploy
echo "Развёрнута версия $(cat deploy/VERSION)"
