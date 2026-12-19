#!/usr/bin/env bash
# Только для нового одноразового стенда.
source "$(dirname "$0")/common.sh"
put() {
  api --fail-with-body -X PUT -H 'Content-Type: application/json' -d "$2" "$URL/api/$1"
}
for name in myapp-local myapp-dev-local myapp-prod-local; do
  put "repositories/$name" '{"rclass":"local","packageType":"generic","repoLayoutRef":"simple-default"}'
done
put repositories/maven-local '{"rclass":"local","packageType":"maven"}'
put repositories/maven-central '{"rclass":"remote","packageType":"maven","url":"https://repo1.maven.org/maven2"}'
put repositories/myapp-all '{"rclass":"virtual","packageType":"maven","repositories":["maven-local","maven-central"]}'
put security/users/developer "$(jq -cn --arg p "$DEV_PASSWORD" '{name:"developer",email:"dev@example.com",password:$p,admin:false,groups:[]}')"
put security/permissions/myapp-dev '{"name":"myapp-dev","includesPattern":"**","repositories":["myapp-local"],"principals":{"users":{"developer":["r","w"]}}}'
