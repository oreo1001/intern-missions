# Docker Level 2 — 실무형 설정 문제

Level 1과 같은 앱을 사용합니다. 포트/DB_HOST/볼륨 문제는 이미 해결된 상태이며,
이번 실습은 에러 메시지 없이도 존재할 수 있는 설정 문제 4가지를 다룹니다.

Level 1을 완료한 뒤 진행하세요.

## 학습 목표

- `depends_on`과 `healthcheck`가 각각 무엇을 보장하는지 이해합니다.
- 시크릿(비밀번호 등)을 `.env`와 변수 치환으로 분리해야 하는 이유를 이해합니다.
- 불필요한 포트 노출이 왜 공격 표면을 넓히는지 이해합니다.
- Dockerfile 레이어 순서가 빌드 캐시에 미치는 영향을 이해합니다.

## 실습

### 1. 콜드 스타트 확인

```bash
docker compose down -v
docker compose up -d --build
docker compose ps app
```

`app`이 `Restarting` 상태를 반복한다면 `docker compose logs app`으로 원인을
확인하고, `depends_on`만으로는 무엇이 보장되지 않는지 설명하세요.

### 2. 원인 수정 후 재확인

`db`에 healthcheck를 추가하고 `app`의 `depends_on` 조건을 `service_healthy`로
바꾼 뒤 1번을 다시 실행해 `app`이 안정적으로 `Up` 상태가 되는지 확인합니다.

### 3. 기본 동작 확인

```bash
curl http://localhost:8000/health
curl http://localhost:8000/db-health
curl -X POST "http://localhost:8000/notes?content=hello"
curl http://localhost:8000/notes
```

### 4. 시크릿 노출 확인

```bash
grep -n "PASSWORD" compose.yml
```

비밀번호가 평문으로 보인다면 `.env.example`을 참고해 `.env`를 만들고,
`compose.yml`이 `${DB_PASSWORD}` 형태로 값을 읽어오도록 바꾸세요. 평문으로 두면
안 되는 이유를 설명하세요.

### 5. 치환 결과 확인

```bash
docker compose config
```

`DB_PASSWORD` 값이 실제 값으로 정상 치환되는지 확인합니다.

### 6. 불필요한 포트 노출 확인

```bash
docker compose ps db
```

`PORTS`에 `0.0.0.0:5432`가 보인다면, `app`이 `db`에 접근하는 데 이 포트가
호스트에 열려 있을 필요가 있는지 확인하고 설명하세요.

### 7. 원인 수정 후 재확인

`db`의 `ports` 설정을 제거하고 6번을 다시 확인합니다. `curl` 동작은 3번과
동일하게 유지되어야 합니다.

### 8. 빌드 캐시 확인

```bash
touch app/main.py
docker compose build app
```

빌드 로그에서 `pip install` 단계가 캐시 없이 다시 실행된다면 `app/Dockerfile`에서
`COPY`와 `RUN pip install`의 순서를 확인하고, 코드 한 줄만 바꿔도 의존성 설치까지
다시 실행되는 이유를 설명하세요.

### 9. 원인 수정 후 재확인

Dockerfile을 수정하고 8번을 다시 실행해 `requirements.txt`가 안 바뀌었을 때
`pip install` 레이어가 캐시되는지 확인합니다.

## 정리

```bash
docker compose down -v
```

## 셀프 체크

```bash
../check.sh week2       # Git Bash / WSL / macOS / Linux
../check.ps1 week2      # Windows PowerShell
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

## 힌트 (막히면 펼치기)

<details>
<summary>힌트 1: 1번에서 app이 계속 Restarting일 때</summary>

`docker compose logs app`을 확인하세요. DB 연결 에러로 죽었다 다시 뜨는 게
반복되면, app이 뜨자마자 DB에 연결을 시도하는데 postgres가 아직 준비 안 됐을
가능성이 있습니다. `depends_on`은 컨테이너가 떠 있는지만 보장하지 연결 가능
여부는 보장하지 않습니다. `db`에 healthcheck를 추가하고 `app`의 `depends_on`을
`condition: service_healthy`로 바꾸세요.
</details>

<details>
<summary>힌트 2: 4번에서 compose.yml에 비밀번호가 그대로 보일 때</summary>

`.env.example`을 참고해 `.env`를 만들고, compose.yml에서 `${DB_PASSWORD}` 형태로
치환하도록 바꾸세요. `.env`는 이미 gitignore 처리돼 있습니다. `docker compose
config`로 치환 결과를 확인할 수 있습니다.
</details>

<details>
<summary>힌트 3: 6번에서 curl은 다 되는데 찾아야 하는 문제</summary>

`docker compose ps`에서 `db`의 PORTS를 확인하세요. `0.0.0.0:5432->5432/tcp`가
보이면 호스트나 같은 네트워크의 누구든 postgres에 직접 접속 가능하다는 뜻입니다.
`app`은 내부 네트워크로 `db:5432`에 접근 가능하므로 호스트에 열 필요가
없습니다.
</details>

<details>
<summary>힌트 4: 8번에서 기능은 멀쩡한데 재빌드가 느릴 때</summary>

`app/Dockerfile`을 확인하세요. `COPY . .`가 `RUN pip install`보다 먼저면 코드
한 줄만 바뀌어도 그 이후 레이어가 전부 캐시 무효화됩니다. `requirements.txt`만
먼저 COPY해서 install하고 나머지 코드를 나중에 COPY하세요.
</details>
