#!/usr/bin/env bash
# 미션 자동 채점 스크립트.
#
# 사용법: ./check.sh <level1|level2|level3>
#
# docker 미션의 check.sh와 달리, 이 스크립트는 컨테이너를 내렸다 다시 올리지
# 않습니다. Linux 미션의 "고치기"는 compose.yml/Dockerfile이 아니라 지금 떠
# 있는 컨테이너 안의 실제 상태(권한, 파일, 프로세스)이기 때문에, 재시작하면
# 그동안 고친 내용이 전부 원래 버그가 있는 이미지 상태로 되돌아갑니다. 그래서
# 반드시 실습을 끝낸 그 컨테이너를 그대로 검사합니다.
set -uo pipefail

# Windows Git Bash(MSYS)가 /root/... 같은 컨테이너 내부 절대경로를 윈도우 경로로
# 잘못 변환하는 것을 막음. macOS/Linux/WSL에서는 아무 영향 없음.
export MSYS_NO_PATHCONV=1

MISSION="${1:-}"
if [[ "$MISSION" != "level1" && "$MISSION" != "level2" && "$MISSION" != "level3" ]]; then
  echo "사용법: $0 <level1|level2|level3>"
  exit 1
fi

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
cd "$SCRIPT_DIR/$MISSION" || exit 1

PASS=0
FAIL=0
pass() { echo "  ✅ $1"; PASS=$((PASS + 1)); }
fail() { echo "  ❌ $1"; FAIL=$((FAIL + 1)); }

is_running() {
  local svc="$1"
  local id
  id="$(docker compose ps -q "$svc" 2>/dev/null)"
  [[ -n "$id" ]] && docker inspect -f '{{.State.Running}}' "$id" 2>/dev/null | grep -q true
}

if [[ "$MISSION" == "level3" ]]; then
  SERVICES=(workstation server)
else
  SERVICES=(sandbox)
fi

for svc in "${SERVICES[@]}"; do
  if ! is_running "$svc"; then
    echo "먼저 'docker compose up -d --build'로 컨테이너를 띄운 뒤 실행하세요 ($svc가 안 떠 있음)."
    exit 1
  fi
done

echo "== [$MISSION] 지금 떠 있는 컨테이너 상태를 검사합니다 (재시작하지 않음) =="

case "$MISSION" in
  level1)
    if docker compose exec -T sandbox test -x /root/deploy/deploy.sh; then
      pass "deploy.sh에 실행 권한이 있음"
    else
      fail "deploy.sh에 실행 권한이 없음 (chmod +x 확인)"
    fi

    docker compose exec -T sandbox bash -c "cd /root/deploy && ./deploy.sh" >/dev/null 2>&1

    OUT="$(docker compose exec -T sandbox cat /root/deploy/output.txt 2>/dev/null | tr -d '\r')"
    if [[ "$OUT" == "Hello, world!" ]]; then
      pass "output.txt 내용이 기대한 값과 일치함 (Hello, world!)"
    else
      fail "output.txt 내용이 다름 (현재: '${OUT:-없음}') — app.conf의 GREETING 값을 확인하세요"
    fi

    if docker compose exec -T sandbox bash -c 'ls /root/deploy/*.tmp' >/dev/null 2>&1; then
      fail "*.tmp 파일이 아직 남아있음 (rm -f *.tmp 확인)"
    else
      pass "*.tmp 파일이 정리됨"
    fi

    if docker compose exec -T sandbox test -f /root/deploy/deploy.sh \
      && docker compose exec -T sandbox test -f /root/deploy/app.conf; then
      pass "deploy.sh / app.conf가 실수로 삭제되지 않고 남아있음"
    else
      fail "deploy.sh 또는 app.conf가 사라짐 (rm -f 범위를 너무 넓게 쓰지 않았는지 확인)"
    fi
    ;;

  level2)
    USAGE="$(docker compose exec -T sandbox df -h /data 2>/dev/null | tail -1 | awk '{print $5}' | tr -d '%\r')"
    if [[ -n "$USAGE" ]] && [[ "$USAGE" -lt 50 ]]; then
      pass "/data 디스크 사용량이 정리됨 (${USAGE}%)"
    else
      fail "/data 디스크 사용량이 여전히 높음 (${USAGE:-확인 불가}%) — 큰 파일을 찾아 지웠는지 확인"
    fi

    if docker compose exec -T sandbox pgrep -f 'python3 /opt/leak.py' >/dev/null 2>&1; then
      fail "메모리를 잡아먹는 프로세스(leak.py)가 아직 떠 있음"
    else
      pass "메모리를 잡아먹던 프로세스가 종료됨"
    fi

    if docker compose exec -T sandbox test -d /var/app/data; then
      pass "/var/app/data 디렉터리가 생성됨"
    else
      fail "/var/app/data 디렉터리가 아직 없음"
    fi

    STATUS="$(docker compose exec -T sandbox cat /var/app/data/status.txt 2>/dev/null | tr -d '\r\n')"
    if [[ "$STATUS" == "ok" ]]; then
      pass "앱이 정상적으로 상태 파일을 기록하고 있음"
    else
      fail "앱이 아직 상태 파일을 정상적으로 기록하지 못함"
    fi
    ;;

  level3)
    if docker compose exec -T server bash -c 'test -s /home/intern/.ssh/authorized_keys'; then
      pass "intern 계정에 키 기반 인증이 설정됨 (ssh-copy-id)"
    else
      fail "intern 계정에 등록된 공개키가 없음 (ssh-copy-id 확인)"
    fi

    OWNER="$(docker compose exec -T server stat -c '%U' /opt/app 2>/dev/null | tr -d '\r')"
    if [[ "$OWNER" == "intern" ]]; then
      pass "/opt/app 소유자가 intern으로 바뀜"
    else
      fail "/opt/app 소유자가 아직 intern이 아님 (현재: ${OWNER:-확인 불가})"
    fi

    if docker compose exec -T server test -f /opt/app/project/notes.txt; then
      pass "server에 project가 정상적으로 풀려있음"
    else
      fail "server의 /opt/app에 project가 없음 (압축 해제 확인)"
    fi

    REMOTE_NOTE="$(docker compose exec -T server cat /opt/app/project/notes.txt 2>/dev/null)"
    LOCAL_NOTE="$(docker compose exec -T workstation cat /root/project/notes.txt 2>/dev/null)"
    if [[ -n "$REMOTE_NOTE" ]] && [[ "$REMOTE_NOTE" == "$LOCAL_NOTE" ]]; then
      pass "전송된 내용이 원본과 동일함 (diff 확인 가능)"
    else
      fail "전송된 내용이 원본과 다름"
    fi

    OLD_LEFT=0
    for f in backup-2024-01-01.tar.gz backup-2024-02-01.tar.gz backup-2024-03-01.tar.gz; do
      if docker compose exec -T server test -f "/tmp/$f"; then
        OLD_LEFT=$((OLD_LEFT + 1))
      fi
    done
    if [[ "$OLD_LEFT" -eq 0 ]]; then
      pass "오래된 백업이 정리됨"
    else
      fail "오래된 백업이 ${OLD_LEFT}개 남아있음"
    fi

    if docker compose exec -T server test -f /tmp/project.tar.gz; then
      pass "방금 올린 백업(project.tar.gz)은 남아있음"
    else
      fail "방금 올린 백업(project.tar.gz)까지 지워짐 — 삭제 범위가 너무 넓었을 수 있음"
    fi
    ;;
esac

echo
echo "== 결과: $PASS 통과 / $FAIL 실패 =="
[[ $FAIL -eq 0 ]]
