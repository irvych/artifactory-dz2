#!/usr/bin/env bash
set -euo pipefail
export DB_PASSWORD=$(openssl rand -hex 16)
export DEV_PASSWORD="Dev!7$(openssl rand -hex 12)"
export ART_PASSWORD="Adm!7$(openssl rand -hex 12)"
for key in "$DB_PASSWORD" "$DEV_PASSWORD" "$ART_PASSWORD"; do echo "::add-mask::$key"; done
export ART_URL=http://localhost:8081/artifactory
docker compose up -d
for i in {1..90}; do
  if curl -fs "$ART_URL/api/system/ping" | grep -q OK; then break; fi
  sleep 6
done
curl -fsS "$ART_URL/api/system/ping"
curl -fsS -u admin:password -X POST -H 'Content-Type: application/json' \
  -d "$(jq -cn --arg p "$ART_PASSWORD" '{userName:"admin",oldPassword:"password",newPassword1:$p,newPassword2:$p}')" \
  "$ART_URL/api/security/users/authorization/changePassword"
bash setup.sh
bash run.sh |& tee results.txt
