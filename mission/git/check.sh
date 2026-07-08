#!/usr/bin/env bash
# 미션 자동 채점 스크립트.
#
# 사용법: ./check.sh <level1>
# 실습 6번(되돌리기 연습)까지 마친 뒤, "정리" 단계(workspace 삭제) 전에 실행하세요.
set -uo pipefail

MISSION="${1:-}"
if [[ "$MISSION" != "level1" ]]; then
  echo "사용법: $0 <level1>"
  exit 1
fi

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
WORKSPACE="$SCRIPT_DIR/$MISSION/workspace"

PASS=0
FAIL=0
pass() { echo "  ✅ $1"; PASS=$((PASS + 1)); }
fail() { echo "  ❌ $1"; FAIL=$((FAIL + 1)); }

if [[ ! -d "$WORKSPACE/.git" ]]; then
  echo "❌ $WORKSPACE 에 git 저장소가 없습니다. 정리(rm -rf workspace) 전에 실행했는지 확인하세요."
  exit 1
fi

cd "$WORKSPACE"

echo "== notes.txt 내용 확인 =="
CONTENT="$(cat notes.txt 2>/dev/null || true)"
if echo "$CONTENT" | grep -q "from A" && echo "$CONTENT" | grep -q "from B"; then
  pass "notes.txt에 feature/a, feature/b 내용이 모두 남아있음"
else
  fail "notes.txt에 두 브랜치 내용이 모두 있어야 함 (충돌 해결 결과 확인)"
fi

if echo "$CONTENT" | grep -qE '^(<{7}|={7}|>{7})'; then
  fail "notes.txt에 병합 충돌 마커가 그대로 남아있음"
else
  pass "충돌 마커가 정리됨"
fi

echo "== 병합 커밋 확인 =="
if [[ "$(git log --merges --oneline | wc -l)" -ge 1 ]]; then
  pass "병합 커밋(부모 2개)이 히스토리에 있음"
else
  fail "병합 커밋을 찾을 수 없음 (4~5번 충돌 병합을 커밋했는지 확인)"
fi

echo "== revert 커밋 확인 =="
if git log --oneline | grep -qi "revert"; then
  pass "revert 커밋이 히스토리에 있음"
else
  fail "revert 커밋을 찾을 수 없음 (6번 git revert를 실행했는지 확인)"
fi

echo
echo "== 결과: $PASS 통과 / $FAIL 실패 =="
[[ $FAIL -eq 0 ]]
