# Docker 트러블슈팅 — Level 2 (심화)

Level 1과 같은 앱. 포트/DB_HOST/볼륨 같은 버그는 이미 고쳐져 있음. 대신 curl 몇 번으로는
안 보일 수도 있는, 실무에 더 가까운 문제 4개가 있음.

Level 1 통과 후 진행.

## Level 1과 다른 점

- 버그가 순서 없이 동시에 존재. 어떤 건 curl이 실패해야 보이고, 어떤 건 다 정상 동작하는
  것처럼 보여도 문제.
- 에러가 없다고 넘어가지 말 것. 설정이 의도대로 동작하는지 확인하는 게 핵심.

## AI 도구

Level 1과 동일 — 써도 되지만 리뷰 때 본인 말로 설명 못하면 통과 안 됨. 이번 버그들은
정답 패턴을 안다고 바로 고쳐지지 않고, 왜 위험하거나 비효율적인지 이해해야 제대로
고쳐짐.

## 목표

기본 동작 (Level 1과 동일):

```bash
docker compose up -d --build
curl http://localhost:8000/health
curl http://localhost:8000/db-health
curl -X POST "http://localhost:8000/notes?content=hello"
curl http://localhost:8000/notes
```

이번 레벨에서만 확인할 것:

```bash
# 1) 콜드 스타트에도 앱이 안 죽어야 함
docker compose down -v
docker compose up -d --build
sleep 1
docker compose ps app     # "Restarting"이 아니라 "Up"

# 2) DB에 호스트에서 직접 붙을 수 있으면 안 됨
docker compose ps db      # PORTS에 0.0.0.0:5432 보이면 안 됨

# 3) 비밀번호가 평문으로 없어야 함
grep -n "PASSWORD" compose.yml   # ${...} 형태여야 함

# 4) 코드만 바꿨을 때 재빌드가 pip install부터 다시 하면 안 됨
touch app/main.py
docker compose build app   # requirements.txt 안 바뀌었으면 캐시 사용
```

셀프 체크:

```bash
../check.sh advanced       # Git Bash / WSL / macOS / Linux
../check.ps1 advanced      # Windows PowerShell
```

## 규칙

1. 버그는 4개, 동시에 존재.
2. 코드부터 뜯어고치지 말고 로그와 설정을 먼저 읽을 것.
3. 막히면 아래 명령어와 힌트만 참고하고, 검색은 최대한 나중에.

## 쓸 수 있는 명령어

```bash
docker compose up -d --build
docker compose ps
docker compose logs -f app
docker compose logs -f db
docker exec -it <container_id_or_name> sh
docker inspect <container>
docker compose config          # 변수 치환 결과 포함 최종 설정
docker compose build --no-cache app   # 캐시 없이 강제 빌드 (비교용)
```

## 힌트 (막히면 순서대로)

<details>
<summary>힌트 1: 처음 up --build 했을 때 app이 계속 Restarting</summary>

`docker compose logs app` 확인. DB 연결 에러로 죽었다 다시 뜨는 게 반복되면, app이
뜨자마자 DB에 연결을 시도하는데 postgres가 아직 준비 안 됐을 가능성. `depends_on`은
컨테이너가 떠 있는지만 보장하지 연결 가능 여부는 보장 안 함. `db`에 healthcheck를
추가하고 `app`의 `depends_on`을 `condition: service_healthy`로.
</details>

<details>
<summary>힌트 2: compose.yml에 비밀번호가 그대로 보일 때</summary>

`.env.example`을 참고해 `.env`를 만들고, compose.yml에서 `${DB_PASSWORD}` 형태로
치환하도록 변경. `.env`는 이미 gitignore 처리됨. `docker compose config`로 치환 확인
가능.
</details>

<details>
<summary>힌트 3: curl은 다 되는데 찾아야 하는 문제</summary>

`docker compose ps`에서 `db`의 PORTS 확인. `0.0.0.0:5432->5432/tcp`가 보이면 호스트나
같은 네트워크의 누구든 postgres에 직접 접속 가능하다는 뜻. `app`은 내부 네트워크로
`db:5432` 접근 가능하니 호스트에 열 필요 없음.
</details>

<details>
<summary>힌트 4: 기능은 멀쩡한데 재빌드가 느릴 때</summary>

`app/Dockerfile` 확인. `COPY . .`이 `RUN pip install`보다 먼저면 코드 한 줄만 바뀌어도
그 이후 레이어가 전부 캐시 무효화됨. `requirements.txt`만 먼저 COPY해서 install하고
나머지 코드를 나중에 COPY.
</details>
