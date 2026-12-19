#!/usr/bin/env bash
source "$(dirname "$0")/../common.sh"
list=$(versions)
KEEP=2
total=$(printf '%s\n' "$list" | grep -c . || true)
if ((total > KEEP)); then
  while read -r v; do
    api -f -X DELETE -o /dev/null "$URL/myapp-local/myapp/$v/"
    echo "Удалено $v"
  done < <(head -n "$((total - KEEP))" <<< "$list")
fi
echo "Остались версии"
versions
