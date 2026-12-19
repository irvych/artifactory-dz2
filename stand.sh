#!/usr/bin/env bash
set -euo pipefail
export DB_PASSWORD=$(openssl rand -hex 16)
export DEV_PASSWORD="Dev!7$(openssl rand -hex 12)"
export ART_PASSWORD="Adm!7$(openssl rand -hex 12)"
for key in "$DB_PASSWORD" "$DEV_PASSWORD" "$ART_PASSWORD"; do echo "::add-mask::$key"; done
export ART_URL=http://localhost:8081/artifactory
# Настройка стандартных репозиториев при первом запуске OSS.
docker compose create
docker compose run --rm --no-deps --user 0 --entrypoint sh artifactory -c '
  dir=/var/opt/jfrog/artifactory/etc/artifactory
  mkdir -p "$dir"
  printf "OnboardingConfiguration:\n  repoTypes:\n    - maven\n" > "$dir/artifactory.config.import.yml"
  chown -R 1030:1030 /var/opt/jfrog/artifactory/etc
'
docker compose up -d
for i in {1..90}; do
  if curl -fs "$ART_URL/api/system/ping" | grep -q OK; then break; fi
  sleep 6
done
curl -fsS "$ART_URL/api/system/ping"
curl -fsS -u admin:password -X POST -H 'Content-Type: application/json' \
  -d "$(jq -cn --arg p "$ART_PASSWORD" '{userName:"admin",oldPassword:"password",newPassword1:$p,newPassword2:$p}')" \
  "$ART_URL/api/security/users/authorization/changePassword"

source ./common.sh
api -f "$URL/api/repositories" > /tmp/repos.json
jq -r '.[] | [.key,.type,.packageType] | @tsv' /tmp/repos.json
# В OSS используем стандартные имена в одноразовой копии скриптов.
work=$(mktemp -d)
cp -r common.sh run.sh setup.sh pro* "$work/"
cd "$work"
localRepo=$(jq -r '[.[] | select(.type=="LOCAL")] | sort_by(.packageType!="Generic") | .[0].key // empty' /tmp/repos.json)
remote=$(jq -r '[.[] | select(.type=="REMOTE" and .packageType=="Maven")] | .[0].key // empty' /tmp/repos.json)
virtual=$(jq -r '[.[] | select(.type=="VIRTUAL" and .packageType=="Maven")] | .[0].key // empty' /tmp/repos.json)
: "${localRepo:?Нет local}"
echo "Стенд OSS: local=$localRepo, remote=$remote, virtual=$virtual"
sed -i "s|myapp-local|$localRepo|g;s|myapp-dev-local|libs-snapshot-local|g;s|myapp-prod-local|libs-release-local|g" common.sh setup.sh pro*/*.sh
if [[ -n $remote && -n $virtual ]]; then
  sed -i "s|maven-central|$remote|g;s|myapp-all|$virtual|g" pro0[67]*/*.sh
fi
# Проверка учётной записи средствами JFrog Access на одноразовом стенде.
for i in {1..40}; do
  if curl -fs http://localhost:8082/router/api/v1/system/health >/dev/null; then break; fi
  sleep 3
done
token=$(api -f -X POST http://localhost:8082/access/api/v1/tokens -d 'username=admin&scope=applied-permissions/user&expires_in=300' | jq -er .access_token) || token=''
if [[ -n $token ]]; then echo "::add-mask::$token"; fi
access() {
  [[ -n $token ]] || return 1
  echo "Настройка $1"
  curl -sS -H "Authorization: Bearer $token" --retry 5 --retry-delay 4 --fail-with-body -H 'Content-Type: application/json' -X POST -d "$2" "http://localhost:8082/access/api/v2/$1"
}
user=$(jq -cn --arg p "$DEV_PASSWORD" '{username:"developer",email:"dev@example.com",password:$p,admin:false}')
permission=$(jq -cn --arg repo "$localRepo" '{name:"myapp-dev",resources:{artifact:{actions:{users:{developer:["READ","WRITE"]}},targets:[{name:$repo,include_patterns:["**"]}]}}}')
if access users "$user" && access permissions "$permission"; then
  echo 'Проверяем разрешения developer'
else
  echo
  echo '::warning::Pro04 требует ручного создания developer в интерфейсе OSS'
  sed -i 's|^bash pro04.*|echo "Права не проверены на этом стенде"|' run.sh
fi
unset token
# Сохраняем результаты в сводке запуска.
echo 'Dev = libs-snapshot-local, prod = libs-release-local'
bash run.sh |& tee results.txt
{
  echo '### Результаты стенда OSS'
  echo '    Локальные хранилища: libs-snapshot-local и libs-release-local'
  sed 's/^/    /' results.txt
} >> "$GITHUB_STEP_SUMMARY"

# Снимок каталога Artifactory с кэшированным JUnit в браузере.
python - <<'PY'
from playwright.sync_api import sync_playwright
from os import environ
with sync_playwright() as p:
    browser = p.chromium.launch(executable_path='/usr/bin/google-chrome')
    page = browser.new_page(http_credentials={'username':'admin','password':environ['ART_PASSWORD']},viewport={'width':1100,'height':600})
    url = 'http://localhost:8081/artifactory/maven-remote-cache/junit/junit/4.13.2/'
    page.goto(url)
    if 'junit-4.13.2.jar' not in page.locator('body').inner_text():
        page.goto(url.replace('/artifactory/', '/artifactory/api/storage/'))
    if 'junit-4.13.2.jar' in page.locator('body').inner_text():
        page.screenshot(path=environ['GITHUB_WORKSPACE']+'/cache.png', full_page=True)
        print('Сохранён снимок каталога кэша')
    browser.close()
PY
