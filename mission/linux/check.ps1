# 미션 자동 채점 스크립트 (PowerShell).
#
# 사용법: .\check.ps1 <level1|level2|level3>
#
# docker 미션의 check.ps1와 달리, 이 스크립트는 컨테이너를 내렸다 다시 올리지
# 않습니다. Linux 미션의 "고치기"는 compose.yml/Dockerfile이 아니라 지금 떠
# 있는 컨테이너 안의 실제 상태(권한, 파일, 프로세스)이기 때문에, 재시작하면
# 그동안 고친 내용이 원래 버그가 있는 이미지 상태로 되돌아갑니다. 그래서 반드시
# 실습을 끝낸 그 컨테이너를 그대로 검사합니다.
param(
    [Parameter(Mandatory = $true)]
    [ValidateSet("level1", "level2", "level3")]
    [string]$Mission
)

$ErrorActionPreference = "Continue"
$scriptDir = Split-Path -Parent $MyInvocation.MyCommand.Path
Set-Location (Join-Path $scriptDir $Mission)

$script:PassCount = 0
$script:FailCount = 0

function Pass($msg) { Write-Host "  OK   $msg" -ForegroundColor Green; $script:PassCount++ }
function Fail($msg) { Write-Host "  FAIL $msg" -ForegroundColor Red; $script:FailCount++ }

function Test-ServiceRunning($svc) {
    $id = (docker compose ps -q $svc 2>$null)
    if (-not $id) { return $false }
    $state = docker inspect -f '{{.State.Running}}' $id 2>$null
    return ($state -eq "true")
}

function Exec-Ok {
    param([string]$Service, [string[]]$Cmd)
    docker compose exec -T $Service @Cmd *> $null
    return ($LASTEXITCODE -eq 0)
}

function Exec-Out {
    param([string]$Service, [string[]]$Cmd)
    return (docker compose exec -T $Service @Cmd 2>$null)
}

$services = if ($Mission -eq "level3") { @("workstation", "server") } else { @("sandbox") }
foreach ($svc in $services) {
    if (-not (Test-ServiceRunning $svc)) {
        Write-Host "먼저 'docker compose up -d --build'로 컨테이너를 띄운 뒤 실행하세요 ($svc가 안 떠 있음)."
        exit 1
    }
}

Write-Host "== [$Mission] 지금 떠 있는 컨테이너 상태를 검사합니다 (재시작하지 않음) =="

switch ($Mission) {
    "level1" {
        if (Exec-Ok "sandbox" @("test", "-x", "/root/deploy/deploy.sh")) {
            Pass "deploy.sh에 실행 권한이 있음"
        } else {
            Fail "deploy.sh에 실행 권한이 없음 (chmod +x 확인)"
        }

        docker compose exec -T sandbox bash -c "cd /root/deploy && ./deploy.sh" *> $null

        $out = (Exec-Out "sandbox" @("cat", "/root/deploy/output.txt")) -join "`n"
        $out = $out.Trim()
        if ($out -eq "Hello, world!") {
            Pass "output.txt 내용이 기대한 값과 일치함 (Hello, world!)"
        } else {
            Fail "output.txt 내용이 다름 (현재: '$out') - app.conf의 GREETING 값을 확인하세요"
        }

        if (Exec-Ok "sandbox" @("bash", "-c", "ls /root/deploy/*.tmp")) {
            Fail "*.tmp 파일이 아직 남아있음 (rm -f *.tmp 확인)"
        } else {
            Pass "*.tmp 파일이 정리됨"
        }

        $deployOk = Exec-Ok "sandbox" @("test", "-f", "/root/deploy/deploy.sh")
        $confOk = Exec-Ok "sandbox" @("test", "-f", "/root/deploy/app.conf")
        if ($deployOk -and $confOk) {
            Pass "deploy.sh / app.conf가 실수로 삭제되지 않고 남아있음"
        } else {
            Fail "deploy.sh 또는 app.conf가 사라짐 (rm -f 범위를 너무 넓게 쓰지 않았는지 확인)"
        }
    }

    "level2" {
        $dfLine = (Exec-Out "sandbox" @("df", "-h", "/data")) | Select-Object -Last 1
        $usage = $null
        if ($dfLine -match '(\d+)%') { $usage = [int]$Matches[1] }
        if ($null -ne $usage -and $usage -lt 50) {
            Pass "/data 디스크 사용량이 정리됨 ($usage%)"
        } else {
            Fail "/data 디스크 사용량이 여전히 높음 ($usage%) - 큰 파일을 찾아 지웠는지 확인"
        }

        if (Exec-Ok "sandbox" @("pgrep", "-f", "python3 /opt/leak.py")) {
            Fail "메모리를 잡아먹는 프로세스(leak.py)가 아직 떠 있음"
        } else {
            Pass "메모리를 잡아먹던 프로세스가 종료됨"
        }

        if (Exec-Ok "sandbox" @("test", "-d", "/var/app/data")) {
            Pass "/var/app/data 디렉터리가 생성됨"
        } else {
            Fail "/var/app/data 디렉터리가 아직 없음"
        }

        $status = ((Exec-Out "sandbox" @("cat", "/var/app/data/status.txt")) -join "").Trim()
        if ($status -eq "ok") {
            Pass "앱이 정상적으로 상태 파일을 기록하고 있음"
        } else {
            Fail "앱이 아직 상태 파일을 정상적으로 기록하지 못함"
        }
    }

    "level3" {
        if (Exec-Ok "server" @("bash", "-c", "test -s /home/intern/.ssh/authorized_keys")) {
            Pass "intern 계정에 키 기반 인증이 설정됨 (ssh-copy-id)"
        } else {
            Fail "intern 계정에 등록된 공개키가 없음 (ssh-copy-id 확인)"
        }

        $owner = ((Exec-Out "server" @("stat", "-c", "%U", "/opt/app")) -join "").Trim()
        if ($owner -eq "intern") {
            Pass "/opt/app 소유자가 intern으로 바뀜"
        } else {
            Fail "/opt/app 소유자가 아직 intern이 아님 (현재: $owner)"
        }

        if (Exec-Ok "server" @("test", "-f", "/opt/app/project/notes.txt")) {
            Pass "server에 project가 정상적으로 풀려있음"
        } else {
            Fail "server의 /opt/app에 project가 없음 (압축 해제 확인)"
        }

        $remoteNote = (Exec-Out "server" @("cat", "/opt/app/project/notes.txt")) -join "`n"
        $localNote = (Exec-Out "workstation" @("cat", "/root/project/notes.txt")) -join "`n"
        if ($remoteNote -and ($remoteNote -eq $localNote)) {
            Pass "전송된 내용이 원본과 동일함 (diff 확인 가능)"
        } else {
            Fail "전송된 내용이 원본과 다름"
        }

        $oldLeft = 0
        foreach ($f in @("backup-2024-01-01.tar.gz", "backup-2024-02-01.tar.gz", "backup-2024-03-01.tar.gz")) {
            if (Exec-Ok "server" @("test", "-f", "/tmp/$f")) { $oldLeft++ }
        }
        if ($oldLeft -eq 0) {
            Pass "오래된 백업이 정리됨"
        } else {
            Fail "오래된 백업이 ${oldLeft}개 남아있음"
        }

        if (Exec-Ok "server" @("test", "-f", "/tmp/project.tar.gz")) {
            Pass "방금 올린 백업(project.tar.gz)은 남아있음"
        } else {
            Fail "방금 올린 백업(project.tar.gz)까지 지워짐 - 삭제 범위가 너무 넓었을 수 있음"
        }
    }
}

Write-Host ""
Write-Host "== 결과: $($script:PassCount) 통과 / $($script:FailCount) 실패 =="
if ($script:FailCount -gt 0) { exit 1 } else { exit 0 }
