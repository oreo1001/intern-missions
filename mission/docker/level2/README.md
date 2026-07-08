# Docker Level 2

Level 1과 같은 앱입니다. 포트/DB_HOST/볼륨 문제는 이미 해결된 상태이며, 이번엔
에러 메시지 없이도 존재할 수 있는 설정 문제 4개를 다룹니다. 버그가 순서 없이
동시에 존재합니다 — 각 단계에서 막히면 그 자리에서 직접 원인을 찾아 고치고
넘어가세요.

Level 1을 완료한 뒤 진행하세요.

## 학습 목표

- `depends_on`과 `healthcheck`가 각각 무엇을 보장하는지 이해합니다.
- 시크릿(비밀번호 등)을 `.env`와 변수 치환으로 분리해야 하는 이유를 이해합니다.
- 불필요한 포트 노출이 왜 공격 표면을 넓히는지 이해합니다.
- Dockerfile 레이어 순서가 빌드 캐시에 미치는 영향을 이해합니다.

## 실습

### 1. 콜드 스타트 확인

```bash
cd mission/docker/level2
docker compose down -v
docker compose up -d --build
docker compose ps app
```

`app`이 `Restarting` 상태를 반복한다면 `docker compose logs app`으로 원인을
찾아 고치세요. `depends_on`만으로는 무엇이 보장되지 않는지 설명할 수 있어야
합니다. (막히면 힌트 1 참고)

### 2. 원인 수정 후 재확인

compose.yml을 고쳤다면 다시 적용해서 확인합니다.

```bash
docker compose down -v
docker compose up -d --build
docker compose ps app
```

`app`이 안정적으로 `Up` 상태가 되는지 확인합니다.

### 3. 기본 동작 확인

```bash
curl http://localhost:8080/health
curl http://localhost:8080/db-health
curl -X POST "http://localhost:8080/notes?content=hello"
curl http://localhost:8080/notes
```

### 4. 시크릿 노출 확인

```bash
grep -n "PASSWORD" compose.yml
```

비밀번호가 평문으로 보인다면 원인을 찾아 고치세요. `.env.example`이 힌트가 될 수
있습니다. 평문으로 두면 안 되는 이유를 설명할 수 있어야 합니다. (막히면 힌트 2
참고)

### 5. 치환 결과 확인 및 재적용

```bash
docker compose config
```

`DB_PASSWORD` 값이 실제 값으로 정상 치환되는지 확인합니다. postgres는 비밀번호를
데이터 디렉터리 **최초 초기화 시점에만** 반영하므로, 이미 예전 비밀번호로
초기화된 볼륨이 남아있다면 반드시 볼륨까지 비우고 다시 올려야 합니다.

```bash
docker compose down -v
docker compose up -d --build
```

3번의 curl 요청들이 다시 성공하는지 확인하세요.

### 6. 불필요한 포트 노출 확인

```bash
docker compose ps db
```

`PORTS`에 `0.0.0.0:5432`가 보인다면, `app`이 `db`에 접근하는 데 이 포트가
호스트에 열려 있을 필요가 있는지 확인하고 원인을 고치세요. (막히면 힌트 3 참고)

### 7. 원인 수정 후 재확인

포트 설정만 바뀐 경우라 재빌드 없이 재적용하면 됩니다.

```bash
docker compose up -d
docker compose ps db
```

`PORTS`에 `0.0.0.0:5432`가 더 이상 안 보이는지, `curl` 동작은 3번과 동일하게
유지되는지 확인합니다.

### 8. 빌드 캐시 확인

```bash
touch app/main.py
docker compose build app
```

빌드 로그에서 `pip install` 단계가 캐시 없이 다시 실행된다면 원인을 찾아
고치세요. 코드 한 줄만 바뀌어도 의존성 설치까지 다시 실행되는 이유를 설명할 수
있어야 합니다. (막히면 힌트 4 참고)

### 9. 원인 수정 후 재확인

Dockerfile을 고쳤다면 다시 확인합니다.

```bash
touch app/main.py
docker compose build app
```

`requirements.txt`가 안 바뀌었을 때 `pip install` 레이어가 `CACHED`로 나오는지
확인합니다.

## 셀프 체크

```bash
../check.sh level2       # Git Bash / WSL / macOS / Linux
../check.ps1 level2      # Windows PowerShell
```

셀프 체크 스크립트가 내부적으로 `down`/`up`을 다시 실행하며 자체적으로
컨테이너와 볼륨을 만듭니다. 통과해도, 리뷰 때 각 버그의 원인과 수정 이유, 왜
위험하거나 비효율적인지를 본인 말로 설명할 수 있어야 합니다.

## 정리

셀프 체크까지 끝난 뒤 리소스를 정리하고 저장소 루트로 돌아옵니다.

```bash
docker compose down -v
cd ../../..
```

## 참고 명령어

```bash
docker compose logs -f app
docker compose logs -f db
docker exec -it <container_id_or_name> sh
docker inspect <container>
docker compose config
docker compose build --no-cache app
```

## 힌트 (막히면 순서대로 펼치기)

<details>
<summary>힌트 1: 1번에서 app이 계속 Restarting일 때</summary>

`docker compose logs app`에서 어떤 예외로 죽는지, 얼마 뒤에 다시 뜨는지 확인하세요.
`depends_on`이 정확히 "컨테이너가 떠 있다"와 "요청을 받을 준비가 됐다" 중 무엇을
보장하는지 문서에서 찾아보고, Compose에 후자를 표현하는 다른 방법이 있는지도
찾아보세요.
</details>

<details>
<summary>힌트 2: 4번에서 compose.yml에 비밀번호가 그대로 보일 때</summary>

`.env.example` 파일이 왜 있는지, 지금 `compose.yml`이 그 파일을 실제로 참조하고
있는지 확인하세요. 값을 파일 밖으로 분리하고 compose.yml에서 그 값을 읽어오게
하는 방법을 Docker Compose 문서에서 찾아보세요.
</details>

<details>
<summary>힌트 3: 6번에서 curl은 다 되는데 찾아야 하는 문제</summary>

`app`이 `db`에 접근하는 경로(같은 네트워크 안에서 서비스 이름으로)와, 호스트에
포트가 열려 있어야만 하는 경우가 실제로 있는지 비교해보세요.
</details>

<details>
<summary>힌트 4: 8번에서 기능은 멀쩡한데 재빌드가 느릴 때</summary>

`app/Dockerfile`에서 `COPY`와 `RUN pip install`의 순서를 확인하세요. Docker
레이어 캐시가 어떤 기준으로 무효화되는지 찾아보세요.
</details>
