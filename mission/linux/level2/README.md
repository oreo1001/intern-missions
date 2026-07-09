# Linux Level 2

Level 1과 같은 방식의 컨테이너지만, 이번엔 컨테이너를 띄우는 순간부터 장애 3개가
동시에 진행 중입니다 — 디스크, 메모리, 그리고 죽어있는 앱의 로그. 실제 서버에서
장애가 났을 때 확인하는 순서(디스크 → 메모리/프로세스 → 로그) 그대로 따라가 보세요.

완료 후 [Level 3](../level3/README.md)로 진행하세요.

## 학습 목표

- `df -h`/`du -sh`로 디스크 사용량과 그 원인이 되는 파일을 찾습니다.
- `free -h`와 `ps aux --sort=-%mem`으로 메모리 상태를 보되, 컨테이너 환경에서
  `free -h`가 보여주는 값의 한계를 이해합니다.
- `kill`과 `kill -9`의 차이(정상 종료 요청 vs 강제 종료)를 이해합니다.
- `grep`으로 대량의 로그에서 에러를 찾고, `tail -f`로 실시간 복구 과정을
  관찰합니다.

## 실습

### 1. 컨테이너 기동 및 진입

```bash
cd mission/linux/level2
docker compose up -d --build
docker compose exec sandbox bash
```

### 2. 디스크 사용량 확인

```bash
df -h
```

`/data` 마운트의 `Use%`가 90% 안팎으로 거의 꽉 차 있습니다.

### 3. 원인 파일 찾아서 정리

```bash
du -sh /data/*
```

용량을 크게 차지하는 파일을 찾아서, **그 파일만 정확히 지정해서** 지우세요.
(막히면 힌트 1 참고)

```bash
rm -f /data/<찾은 파일명>
df -h
```

`/data`의 `Use%`가 크게 줄었는지 확인하세요.

### 4. 메모리 확인

```bash
free -h
```

생각보다 여유로워 보일 수 있습니다. 컨테이너 안에서 `free -h`는 **컨테이너가
아니라 이 컨테이너를 실행 중인 호스트 전체의 메모리**를 보여주기 때문입니다.
그래서 "얼마나 남았나"보다 "어떤 프로세스가 유난히 많이 쓰고 있나"를 봐야
합니다.

### 5. 프로세스별 메모리 확인

```bash
ps aux --sort=-%mem | head
```

`%MEM`/`RSS` 컬럼 기준으로 눈에 띄게 많이 잡고 있는 프로세스를 찾으세요. (막히면
힌트 2 참고)

### 6. 프로세스 종료

```bash
kill <PID>
sleep 1
ps aux --sort=-%mem | head
```

여전히 떠 있다면 정상 종료 요청을 무시하고 있는 것입니다. 강제 종료로
확인하세요.

```bash
kill -9 <PID>
```

`kill`과 `kill -9`가 프로세스에게 각각 어떤 신호를 보내는 것인지, 왜 결과가
다를 수 있는지 설명할 수 있어야 합니다.

### 7. 앱 로그 확인

```bash
wc -l /var/log/app.log
tail -n 20 /var/log/app.log
```

로그 줄 수가 상당히 많습니다. 최근 줄만 봐서는 정상 흐름(`INFO`)과 에러가 섞여
있는지 바로 안 보일 수 있습니다.

### 8. 에러 찾기

```bash
grep -n "ERROR" /var/log/app.log | tail -5
```

에러 메시지에 실패한 이유와 경로가 같이 찍혀 있습니다. (막히면 힌트 3 참고)

### 9. 원인 수정

에러 메시지에 나온 경로를 정확히 확인하고, 없는 디렉터리를 만드세요.

```bash
mkdir -p <에러 메시지에 나온 디렉터리 경로>
```

### 10. 복구 확인

```bash
tail -f /var/log/app.log
```

`ERROR` 대신 정상 메시지가 나오기 시작하는지 실시간으로 지켜보세요.
(`Ctrl+C`로 중단)

```bash
cat /var/app/data/status.txt
```

## 셀프 체크

```bash
exit
../check.sh level2        # Git Bash / WSL / macOS / Linux
../check.ps1 level2       # Windows PowerShell
```

셀프 체크는 지금 떠 있는 컨테이너 상태를 그대로 검사합니다. 통과해도, 리뷰
때 각 장애의 원인과 진단 순서를 본인 말로 설명할 수 있어야 합니다.

## 정리

셀프 체크까지 끝난 뒤 컨테이너를 정리하고 저장소 루트로 돌아옵니다.

```bash
docker compose down -v
cd ../../..
```

## 참고 명령어

```bash
top                    # 실시간으로 프로세스/자원 사용량 보기 (q로 종료)
ss -tulnp              # 어떤 프로세스가 어떤 포트를 듣고 있는지 (실무에서 "포트 충돌" 진단용)
lsof -i :8080           # 특정 포트를 누가 물고 있는지 확인
du -sh --max-depth=1 /some/dir
find / -size +50M -type f 2>/dev/null
```

## 힌트 (막히면 순서대로 펼치기)

<details>
<summary>힌트 1: 3번에서 큰 파일을 못 찾을 때</summary>

`du -sh /data/*`는 `/data` 바로 아래 있는 파일/디렉터리별 용량을 보여줍니다.
결과를 눈으로 훑어서 유난히 큰 항목을 찾으세요. 여러 파일이 섞여 있을 땐
`du -sh /data/* | sort -h`처럼 정렬해서 보면 더 빠릅니다.
</details>

<details>
<summary>힌트 2: 5번에서 수상한 프로세스를 못 찾을 때</summary>

정상적인 서버 프로세스에 비해 `%MEM`이나 `RSS`(실제 메모리 사용량, KB 단위)가
유난히 큰 항목이 있는지 보세요. `COMMAND` 컬럼에 어떤 스크립트를 실행 중인지도
같이 확인하면 범인을 좁히기 쉽습니다.
</details>

<details>
<summary>힌트 3: 8번에서 에러 메시지를 해석하기 어려울 때</summary>

Python의 `FileNotFoundError`/`No such file or directory` 메시지는 보통 어떤
경로에 접근하려다 실패했는지를 그대로 알려줍니다. 메시지에 나온 경로가 실제로
존재하는지 `ls -la <경로의 상위 디렉터리>`로 확인해보세요.
</details>
