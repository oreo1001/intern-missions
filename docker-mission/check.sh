#!/usr/bin/env bash
# 미션 자동 채점 스크립트. 이걸 통과했다고 끝나는 게 아니라,
# 리뷰 때 각 버그를 본인 말로 설명할 수 있어야 진짜 끝입니다.
#
# 사용법: ./check.sh <basic|advanced>
set -uo pipefail

MISSION="${1:-}"
if [[ "$MISSION" != "basic" && "$MISSION" != "advanced" ]]; then
  echo "사용법: $0 <basic|advanced>"
  exit 1
fi

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
cd "$SCRIPT_DIR/$MISSION" || exit 1

PASS=0
FAIL=0
pass() { echo "  ✅ $1"; PASS=$((PASS + 1)); }
fail() { echo "  ❌ $1"; FAIL=$((FAIL + 1)); }

wait_for_health() {
  for _ in $(seq 1 15); do
    if curl -sf http://localhost:8000/health >/dev/null 2>&1; then
      return 0
    fi
    sleep 1
  done
  return 1
}

# postgres가 컨테이너 시작 직후 내부적으로 한 번 재시작하는 초기화 과정을 거치는 동안은
# db-health/notes 요청이 "connection refused"로 실패할 수 있습니다 (정상적인 초기화 지연이지
# 미션 버그가 아님). 그래서 한 번만 찔러보고 fail 처리하지 않고, 짧게 재시도합니다.
# 진짜 버그(DB_HOST=localhost 등)라면 재시도해도 계속 실패하므로 결과는 달라지지 않습니다.
retry_until_match() {
  local tries="$1" pattern="$2"; shift 2
  local out=""
  for _ in $(seq 1 "$tries"); do
    out="$(curl -s "$@" 2>/dev/null)"
    if echo "$out" | grep -q "$pattern"; then
      printf '%s' "$out"
      return 0
    fi
    sleep 1
  done
  printf '%s' "$out"
  return 1
}

echo "== [$MISSION] 콜드 스타트: docker compose up -d --build =="
docker compose down -v >/dev/null 2>&1
docker compose up -d --build

if wait_for_health; then
  pass "콜드 스타트에서 app이 15초 안에 응답함"
else
  fail "콜드 스타트에서 app이 15초 안에 응답하지 않음 (docker compose logs app 확인)"
fi

if [[ "$MISSION" == "advanced" ]]; then
  sleep 2
  PS_APP="$(docker compose ps app)"
  if echo "$PS_APP" | grep -qi "restarting"; then
    fail "app이 재시작 루프에 빠져 있음 (healthcheck/depends_on 확인)"
  else
    pass "app이 재시작 루프 없이 안정적으로 떠 있음"
  fi
fi

echo "== 기본 엔드포인트 =="
if curl -sf http://localhost:8000/health >/dev/null; then
  pass "/health 200 OK"
else
  fail "/health 실패"
fi

if DBHEALTH="$(retry_until_match 10 '"db_status":[[:space:]]*"connected"' http://localhost:8000/db-health)"; then
  pass "/db-health connected"
else
  fail "/db-health 실패 (응답: $DBHEALTH)"
fi

if POSTOUT="$(retry_until_match 10 '"id"' -X POST "http://localhost:8000/notes?content=check-script")"; then
  pass "POST /notes 성공"
else
  fail "POST /notes 실패 (응답: $POSTOUT)"
fi

if NOTES="$(retry_until_match 10 "check-script" http://localhost:8000/notes)"; then
  pass "GET /notes에 방금 넣은 노트가 보임"
else
  fail "GET /notes에 방금 넣은 노트가 안 보임"
fi

echo "== 재시작 후 데이터 유지 (volume) =="
docker compose down
docker compose up -d
wait_for_health >/dev/null
if NOTES2="$(retry_until_match 10 "check-script" http://localhost:8000/notes)"; then
  pass "재시작 후에도 노트가 남아있음"
else
  fail "재시작 후 노트가 사라짐 (volume 확인, 응답: $NOTES2)"
fi

if [[ "$MISSION" == "advanced" ]]; then
  echo "== [advanced 전용] db 포트가 호스트에 열려있으면 안 됨 =="
  PS_DB="$(docker compose ps db)"
  if echo "$PS_DB" | grep -q "0.0.0.0:5432"; then
    fail "db의 5432 포트가 호스트에 노출돼 있음 (compose.yml의 db.ports 확인)"
  else
    pass "db 포트가 호스트에 노출돼 있지 않음"
  fi

  echo "== [advanced 전용] compose.yml에 비밀번호가 평문으로 있으면 안 됨 =="
  BAD_LINES="$(grep -E '(DB_PASSWORD|POSTGRES_PASSWORD):' compose.yml | grep -v '\$')"
  if [[ -n "$BAD_LINES" ]]; then
    fail "compose.yml에 비밀번호로 보이는 값이 평문으로 있음: ${BAD_LINES}"
  else
    pass "compose.yml의 비밀번호가 변수(\${...})로 치환되고 있음"
  fi

  echo "  ℹ️  빌드 캐시 레이어 순서는 스크립트로 자동 확인하지 않습니다."
  echo "     'touch app/main.py && docker compose build app' 결과를 직접 눈으로 확인하세요."
fi

echo
echo "== 결과: $PASS 통과 / $FAIL 실패 =="
[[ $FAIL -eq 0 ]]
