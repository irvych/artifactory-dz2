#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")"
publish() { bash pro02-publish/publish.sh "$1"; }
echo 'Pro 01'
for v in 1.0.{0..4}; do publish "$v"; done
bash pro01-cleanup/cleanup.sh
source ./common.sh
[[ $(versions) == $'1.0.3\n1.0.4' ]]
echo 'Pro 02'
publish 1.1.0
status=0
ART_PASSWORD=incorrect publish 1.1.0 || status=$?
echo "Код выхода с неверным паролем $status"
[[ $status == 1 ]]
echo 'Pro 03'
bash pro03-deploy/deploy.sh
publish 1.1.1
bash pro03-deploy/deploy.sh
echo 'Pro 04'
bash pro04-permissions/check.sh
echo 'Pro 05'
bash pro05-secrets/check.sh
echo 'Pro 06'
bash pro06-remote/check.sh
echo 'Pro 07'
bash pro07-virtual/check.sh
echo 'Pro 08'
bash pro08-promotion/promote.sh
echo 'Pro 09'
bash pro09-pipeline/pipeline.sh 1.3.0
if bash pro09-pipeline/pipeline.sh 9.9.9; then exit 1; fi
echo 'Неизвестная версия отклонена'
