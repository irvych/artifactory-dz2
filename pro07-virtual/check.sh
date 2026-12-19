#!/usr/bin/env bash
source "$(dirname "$0")/../common.sh"
code=$(api -o /dev/null -w '%{http_code}' "$URL/myapp-all/junit/junit/4.13.2/junit-4.13.2.jar")
echo "myapp-all HTTP $code"
[[ $code == 200 ]]
