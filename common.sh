set -euo pipefail
ROOT=$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)
URL=${ART_URL:-http://localhost:8081/artifactory}
URL=${URL%/}
: "${ART_PASSWORD:?Задайте переменную ART_PASSWORD}"
api() { curl -sS --max-time 120 -u "${ART_USER:-admin}:$ART_PASSWORD" "$@"; }
versions() {
  api -f "$URL/api/storage/myapp-local/myapp/" |
    jq -r '.children[] | select(.folder) | .uri | ltrimstr("/")' |
    awk '/^[0-9]+[.][0-9]+[.][0-9]+$/' | sort -Vu
}
sha() { sha256sum "$1" | cut -d' ' -f1; }
