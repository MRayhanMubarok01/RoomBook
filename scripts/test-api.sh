#!/usr/bin/env bash
# Pemakaian: USER_PASS=... ADMIN_PASS=... scripts/test-api.sh [BASE_URL]
set -euo pipefail
BASE=${1:-http://localhost:8080}
: "${USER_PASS:?isi USER_PASS}" "${ADMIN_PASS:?isi ADMIN_PASS}"
TMP=$(mktemp -d)
trap 'rm -rf "$TMP"' EXIT

call() { # peran METHOD path [json]
  local jar="$TMP/$1"
  curl -sS -b "$jar" -c "$jar" -X "$2" "$BASE$3" -H 'Content-Type: application/json' \
    ${4:+-d "$4"} -w '\nHTTP %{http_code}\n'
}
step() { printf '\n=== %s ===\n' "$1"; }
booking() { printf '{"equipment_id":%s,"start":"%sT%s","end":"%sT%s","purpose":"%s"}' "$1" "$DAY" "$2" "$DAY" "$3" "$4"; }
new_id() { grep -o '"booking":{"id":[0-9]*' | grep -o '[0-9]*$'; }
DAY=${DAY:-$(date -d '+7 day' +%F)}

step "health dan readiness"; call anon GET /api/health; call anon GET /api/readyz
step "tanpa login (harus 401)"; call anon GET /api/bookings
step "login user dan admin"
call user POST /api/login "{\"username\":\"mhs_budi\",\"password\":\"$USER_PASS\"}"
call admin POST /api/login "{\"username\":\"admin_lab\",\"password\":\"$ADMIN_PASS\"}"

step "user membuat booking (201)"
OUT=$(call user POST /api/bookings "$(booking 1 10:00 12:00 UJI-API)"); echo "$OUT"
MINE=$(echo "$OUT" | new_id)
step "bentrok jadwal (409)"; call user POST /api/bookings "$(booking 1 11:00 13:00 UJI-BENTROK)"

step "admin membuat booking (201)"
OUT=$(call admin POST /api/bookings "$(booking 2 08:00 09:00 UJI-ADMIN)"); echo "$OUT"
THEIRS=$(echo "$OUT" | new_id)
step "user mengubah booking admin (403)"; call user PUT "/api/bookings/$THEIRS" "$(booking 2 09:00 10:00 UJI)"
step "user menghapus booking admin (403)"; call user DELETE "/api/bookings/$THEIRS"
step "tukar ke alat dan jam yang bentrok (409)"; call user PUT "/api/bookings/$MINE" "$(booking 2 08:30 09:30 UJI-API)"
step "reschedule dan tukar alat (200)"; call user PUT "/api/bookings/$MINE" "$(booking 2 13:00 15:00 UJI-API)"
step "daftar alat dan statistik"; call user GET /api/equipments; call user GET /api/stats
step "admin melihat semua booking"; call admin GET /api/bookings
step "admin membatalkan booking user (200)"; call admin DELETE "/api/bookings/$MINE"
call admin DELETE "/api/bookings/$THEIRS"
step "logout lalu akses lagi (401)"; call user POST /api/logout; call user GET /api/bookings
