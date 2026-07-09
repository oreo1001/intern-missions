#!/bin/bash
set -e

mkdir -p /var/log
: > /var/log/app.log

# 버그 1: /data(tmpfs 200m)가 거의 꽉 차도록 더미 파일을 미리 채워둠
dd if=/dev/zero of=/data/mystery.bin bs=1M count=185 status=none

# 버그 2: 메모리를 계속 붙잡고 있는 프로세스 (이름으로 바로 알아채지 못하게 함)
python3 /opt/leak.py &

# 버그 3: /var/app/data 디렉터리가 없어서 상태 파일 기록에 계속 실패하는 앱
python3 /opt/app.py >> /var/log/app.log 2>&1 &

exec sleep infinity
