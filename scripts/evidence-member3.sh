#!/usr/bin/env bash
# Ambil semua bukti Anggota 3 dari bastion (cc2) setelah deploy.
# Pemakaian: USER_PASS=... ADMIN_PASS=... scripts/evidence-member3.sh
set -uo pipefail
NS=roombook
OUT=evidence/member3
: "${USER_PASS:?isi USER_PASS}" "${ADMIN_PASS:?isi ADMIN_PASS}"
mkdir -p "$OUT"
DAY=${DAY:-$(date -d '+9 day' +%F)}
export DAY

kubectl -n "$NS" port-forward svc/roombook-web-svc 8080:80 >/dev/null 2>&1 &
PF=$!
trap 'kill $PF 2>/dev/null' EXIT
sleep 3

{
  echo "# Perintah: scripts/test-api.sh http://localhost:8080 (port-forward dari cc2)"
  scripts/test-api.sh http://localhost:8080
} 2>&1 | tee "$OUT/uji-api-kluster.txt"

{
  echo "# Perintah: 10 request dari dalam pod web ke http://roombook-web-svc"
  kubectl -n "$NS" get pods -l app=roombook-web -o wide
  kubectl -n "$NS" exec deploy/roombook-web -- python -c \
    "import urllib.request as u, json; [print(json.load(u.urlopen('http://roombook-web-svc/api/health'))['pod']) for _ in range(10)]"
} 2>&1 | tee "$OUT/uji-load-balancing.txt"

{
  echo "# Perintah: scripts/race-test.py dijalankan dalam pod web, 20 request bersamaan ke Service"
  kubectl -n "$NS" exec -i deploy/roombook-web -- \
    env U=mhs_budi P="$USER_PASS" DAY="$DAY" python - < scripts/race-test.py
} 2>&1 | tee "$OUT/uji-bentrok-bersamaan.txt"

echo "Selesai. Periksa $OUT/ lalu commit."
