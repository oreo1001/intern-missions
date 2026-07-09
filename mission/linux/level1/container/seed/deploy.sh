#!/bin/bash
set -euo pipefail
cd "$(dirname "$0")"
source app.conf
echo "${GREETING}, world!" > output.txt
echo "deploy 완료: output.txt 생성됨"
