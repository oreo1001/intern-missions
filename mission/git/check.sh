#!/usr/bin/env bash
# 미션 자동 채점 스크립트.
#
# 사용법: ./check.sh <level1|level2|level3>
# 각 레벨의 실습을 마친 뒤, "정리" 단계(workspace 삭제) 전에 실행하세요.
set -uo pipefail

MISSION="${1:-}"
if [[ "$MISSION" != "level1" && "$MISSION" != "level2" && "$MISSION" != "level3" ]]; then
  echo "사용법: $0 <level1|level2|level3>"
  exit 1
fi

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
WORKSPACE="$SCRIPT_DIR/$MISSION/workspace"

PASS=0
FAIL=0
pass() { echo "  ✅ $1"; PASS=$((PASS + 1)); }
fail() { echo "  ❌ $1"; FAIL=$((FAIL + 1)); }

if [[ ! -d "$WORKSPACE" ]]; then
  echo "❌ $WORKSPACE 가 없습니다. 정리(rm -rf workspace) 전에 실행했는지 확인하세요."
  exit 1
fi

if [[ "$MISSION" == "level1" ]]; then
  if [[ ! -d "$WORKSPACE/.git" ]]; then
    echo "❌ $WORKSPACE 에 git 저장소가 없습니다."
    exit 1
  fi
  cd "$WORKSPACE"

  echo "== 브랜치 정리 확인 =="
  if git show-ref --verify --quiet refs/heads/feature/login; then
    fail "feature/login 브랜치가 아직 남아있음 (5번: git branch -D로 삭제했는지 확인)"
  else
    pass "feature/login 브랜치가 삭제됨"
  fi

  if git show-ref --verify --quiet refs/heads/feature/signup; then
    pass "feature/signup 브랜치가 있음"
  else
    fail "feature/signup 브랜치를 찾을 수 없음 (4번을 실행했는지 확인)"
  fi

  echo "== 현재 브랜치 확인 =="
  CURRENT="$(git branch --show-current)"
  if [[ "$CURRENT" == "main" || "$CURRENT" == "master" ]]; then
    pass "현재 브랜치가 main(또는 master)임"
  else
    fail "현재 브랜치가 main이 아님 (지금: $CURRENT)"
  fi

  echo "== detached HEAD 이력 확인 =="
  if git reflog show HEAD 2>/dev/null | grep -qi "checkout"; then
    pass "6번의 checkout 이동 기록이 reflog에 남아있음"
  else
    fail "checkout 이동 기록을 reflog에서 찾을 수 없음 (6번을 실행했는지 확인)"
  fi

elif [[ "$MISSION" == "level2" ]]; then
  if [[ ! -d "$WORKSPACE/project/.git" ]]; then
    echo "❌ workspace/project 가 없습니다. 1번을 실행했는지 확인하세요."
    exit 1
  fi

  echo "== 태그 확인 =="
  cd "$WORKSPACE/project"
  if git rev-parse v0.1.0 >/dev/null 2>&1 && [[ "$(git cat-file -t v0.1.0)" == "commit" ]]; then
    pass "v0.1.0이 lightweight 태그로 존재함"
  else
    fail "v0.1.0 lightweight 태그를 찾을 수 없음"
  fi

  if git rev-parse v0.2.0 >/dev/null 2>&1 && [[ "$(git cat-file -t v0.2.0)" == "tag" ]]; then
    pass "v0.2.0이 annotated 태그로 존재함"
  else
    fail "v0.2.0 annotated 태그를 찾을 수 없음 (git tag -a로 만들었는지 확인)"
  fi

  echo "== fork 시뮬레이션 확인 =="
  if [[ -d "$WORKSPACE/my-fork/.git" ]]; then
    if git -C "$WORKSPACE/my-fork" remote | grep -q "^upstream$"; then
      pass "my-fork에 upstream 원격이 등록됨"
    else
      fail "my-fork에 upstream 원격이 없음 (3번을 실행했는지 확인)"
    fi
  else
    fail "workspace/my-fork 가 없음 (3번을 실행했는지 확인)"
  fi

  echo "== fork 동기화 확인 =="
  if grep -q "update from upstream" "$WORKSPACE/my-fork/app.txt" 2>/dev/null; then
    pass "upstream의 변경이 my-fork에 반영됨 (5번의 fetch/merge 확인)"
  else
    fail "my-fork/app.txt에 upstream 변경이 안 보임 (5번을 실행했는지 확인)"
  fi

  echo "== PR 흉내 확인 =="
  if grep -q "my feature" "$WORKSPACE/project/app.txt" 2>/dev/null; then
    pass "my-fork의 변경이 project에 반영됨 (6번의 pull 확인)"
  else
    fail "project/app.txt에 my-fork의 변경이 안 보임 (6번을 실행했는지 확인)"
  fi

elif [[ "$MISSION" == "level3" ]]; then
  if [[ ! -d "$WORKSPACE/.git" ]]; then
    echo "❌ $WORKSPACE 에 git 저장소가 없습니다."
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
fi

echo
echo "== 결과: $PASS 통과 / $FAIL 실패 =="
[[ $FAIL -eq 0 ]]
