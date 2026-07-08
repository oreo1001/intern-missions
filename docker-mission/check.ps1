# 미션 자동 채점 스크립트 (PowerShell). 통과했다고 끝나는 게 아니라,
# 리뷰 때 각 버그를 본인 말로 설명할 수 있어야 진짜 끝입니다.
#
# 사용법: .\check.ps1 <basic|advanced>
param(
    [Parameter(Mandatory = $true)]
    [ValidateSet("basic", "advanced")]
    [string]$Mission
)

$ErrorActionPreference = "Continue"
$scriptDir = Split-Path -Parent $MyInvocation.MyCommand.Path
Set-Location (Join-Path $scriptDir $Mission)

$script:PassCount = 0
$script:FailCount = 0

function Pass($msg) { Write-Host "  OK   $msg" -ForegroundColor Green; $script:PassCount++ }
function Fail($msg) { Write-Host "  FAIL $msg" -ForegroundColor Red; $script:FailCount++ }

function Wait-ForHealth {
    for ($i = 0; $i -lt 15; $i++) {
        try {
            $r = Invoke-WebRequest -Uri "http://localhost:8000/health" -UseBasicParsing -TimeoutSec 2
            if ($r.StatusCode -eq 200) { return $true }
        } catch {}
        Start-Sleep -Seconds 1
    }
    return $false
}

# postgres가 컨테이너 시작 직후 내부적으로 한 번 재시작하는 초기화 과정을 거치는 동안은
# db-health/notes 요청이 실패할 수 있습니다 (정상적인 초기화 지연이지 미션 버그가 아님).
# 그래서 한 번만 찔러보고 fail 처리하지 않고, 짧게 재시도합니다. 진짜 버그(DB_HOST=localhost
# 등)라면 재시도해도 계속 실패하므로 결과는 달라지지 않습니다.
function Invoke-RetryRestMethod {
    param([scriptblock]$Request, [scriptblock]$IsOk, [int]$Tries = 10)
    $result = $null
    for ($i = 0; $i -lt $Tries; $i++) {
        try {
            $result = & $Request
            if (& $IsOk $result) { return @{ Ok = $true; Result = $result } }
        } catch {
            $result = $_.Exception.Message
        }
        Start-Sleep -Seconds 1
    }
    return @{ Ok = $false; Result = $result }
}

Write-Host "== [$Mission] 콜드 스타트: docker compose up -d --build =="
docker compose down -v *> $null
docker compose up -d --build

if (Wait-ForHealth) {
    Pass "콜드 스타트에서 app이 15초 안에 응답함"
} else {
    Fail "콜드 스타트에서 app이 15초 안에 응답하지 않음 (docker compose logs app 확인)"
}

if ($Mission -eq "advanced") {
    Start-Sleep -Seconds 2
    $psApp = docker compose ps app | Out-String
    if ($psApp -match "(?i)restarting") {
        Fail "app이 재시작 루프에 빠져 있음 (healthcheck/depends_on 확인)"
    } else {
        Pass "app이 재시작 루프 없이 안정적으로 떠 있음"
    }
}

Write-Host "== 기본 엔드포인트 =="
try {
    $r = Invoke-WebRequest -Uri "http://localhost:8000/health" -UseBasicParsing -TimeoutSec 3
    if ($r.StatusCode -eq 200) { Pass "/health 200 OK" } else { Fail "/health 비정상 응답" }
} catch { Fail "/health 실패" }

$dbCheck = Invoke-RetryRestMethod -Request { Invoke-RestMethod -Uri "http://localhost:8000/db-health" -TimeoutSec 3 } -IsOk { param($r) $r.db_status -eq "connected" }
if ($dbCheck.Ok) { Pass "/db-health connected" } else { Fail "/db-health 실패 (응답: $($dbCheck.Result | ConvertTo-Json -Compress))" }

$postCheck = Invoke-RetryRestMethod -Request { Invoke-RestMethod -Method Post -Uri "http://localhost:8000/notes?content=check-script" -TimeoutSec 3 } -IsOk { param($r) $null -ne $r.id }
if ($postCheck.Ok) { Pass "POST /notes 성공" } else { Fail "POST /notes 실패 (응답: $($postCheck.Result))" }

$getCheck = Invoke-RetryRestMethod -Request { Invoke-RestMethod -Uri "http://localhost:8000/notes" -TimeoutSec 3 } -IsOk { param($r) $r | Where-Object { $_.content -eq "check-script" } }
if ($getCheck.Ok) { Pass "GET /notes에 방금 넣은 노트가 보임" } else { Fail "GET /notes에 방금 넣은 노트가 안 보임" }

Write-Host "== 재시작 후 데이터 유지 (volume) =="
docker compose down
docker compose up -d
Wait-ForHealth | Out-Null
$persistCheck = Invoke-RetryRestMethod -Request { Invoke-RestMethod -Uri "http://localhost:8000/notes" -TimeoutSec 3 } -IsOk { param($r) $r | Where-Object { $_.content -eq "check-script" } }
if ($persistCheck.Ok) { Pass "재시작 후에도 노트가 남아있음" } else { Fail "재시작 후 노트가 사라짐 (volume 확인, 응답: $($persistCheck.Result))" }

if ($Mission -eq "advanced") {
    Write-Host "== [advanced 전용] db 포트가 호스트에 열려있으면 안 됨 =="
    $psDb = docker compose ps db | Out-String
    if ($psDb -match "0\.0\.0\.0:5432") {
        Fail "db의 5432 포트가 호스트에 노출돼 있음 (compose.yml의 db.ports 확인)"
    } else {
        Pass "db 포트가 호스트에 노출돼 있지 않음"
    }

    Write-Host "== [advanced 전용] compose.yml에 비밀번호가 평문으로 있으면 안 됨 =="
    $badLines = Select-String -Path "compose.yml" -Pattern "(DB_PASSWORD|POSTGRES_PASSWORD):" |
        Where-Object { $_.Line -notmatch '\$' }
    if ($badLines) {
        Fail ("compose.yml에 비밀번호로 보이는 값이 평문으로 있음: " + ($badLines.Line -join "; "))
    } else {
        Pass "compose.yml의 비밀번호가 변수(`${...})로 치환되고 있음"
    }

    Write-Host "  INFO 빌드 캐시 레이어 순서는 스크립트로 자동 확인하지 않습니다."
    Write-Host "       코드 한 줄 수정 후 'docker compose build app' 결과를 직접 눈으로 확인하세요."
}

Write-Host ""
Write-Host "== 결과: $($script:PassCount) 통과 / $($script:FailCount) 실패 =="
if ($script:FailCount -gt 0) { exit 1 } else { exit 0 }
