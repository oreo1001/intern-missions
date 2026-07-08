# Docker Level 1 — 컨테이너 네트워킹과 볼륨

FastAPI + PostgreSQL 앱을 Docker Compose로 기동하면서 컨테이너 네트워크 바인딩,
서비스 디스커버리, 볼륨을 통한 데이터 영속성을 다룹니다.

완료 후 [Level 2](../week2/README.md)로 진행하세요.

## 학습 목표

- 컨테이너가 `0.0.0.0`이 아닌 주소에 바인딩되면 포트 매핑이 정상이어도 왜 접근이
  안 되는지 이해합니다.
- Docker Compose 네트워크에서 서비스 이름이 어떻게 DNS 호스트명으로 동작하는지
  이해합니다.
- 볼륨을 선언하는 것과, 이미지가 실제로 데이터를 쓰는 경로에 정확히 마운트하는
  것의 차이를 이해합니다.

## 실습

### 1. 앱 기동

```bash
docker compose up -d --build
docker compose ps
```

`app`과 `db` 모두 `Up` 상태인지 확인합니다.

### 2. 헬스체크 확인

```bash
curl http://localhost:8000/health
```

`docker compose ps`의 포트 매핑(`0.0.0.0:8000->8000/tcp`)이 정상인데도 요청이
실패한다면, 컨테이너 내부에서 같은 요청을 실행해 비교해봅니다.

```bash
docker exec -it <app 컨테이너> sh -c "curl -s localhost:8000/health"
```

컨테이너 안에서는 성공하고 호스트에서는 실패한다면, `app/Dockerfile`의 `CMD`에서
uvicorn에 넘기는 `--host` 값을 확인하고 이 차이가 왜 발생하는지 설명하세요.

### 3. 원인 수정 후 재확인

원인을 수정하고 다시 빌드해서 2번 요청이 성공하는지 확인합니다.

```bash
docker compose up -d --build
curl http://localhost:8000/health
```

### 4. DB 연결 확인

```bash
curl http://localhost:8000/db-health
```

응답의 `db_status`와 `db_host` 값을 확인합니다. 실패한다면 `db_host`에 어떤 값이
찍히는지, 컨테이너 간 통신에서 그 값이 왜 문제가 되는지 설명하세요.

### 5. 원인 수정 후 재확인

`compose.yml`에서 `app`의 `DB_HOST` 값을 수정하고 다시 확인합니다.

### 6. 데이터 생성 및 조회

```bash
curl -X POST "http://localhost:8000/notes?content=hello"
curl http://localhost:8000/notes
```

### 7. 재시작 후 데이터 유지 확인

```bash
docker compose down
docker compose up -d
curl http://localhost:8000/notes
```

방금 만든 노트가 사라졌다면 `docker volume ls`로 볼륨이 실제로 만들어져 있는지,
`compose.yml`의 마운트 경로가 postgres 공식 이미지가 데이터를 쓰는 경로와 정확히
일치하는지 비교하고 무엇이 달랐는지 설명하세요.

### 8. 원인 수정 후 재확인

수정 후 7번을 다시 실행해 데이터가 유지되는지 확인합니다.

## 정리

```bash
docker compose down -v
```

## 셀프 체크

```bash
../check.sh week1       # Git Bash / WSL / macOS / Linux
../check.ps1 week1      # Windows PowerShell
```

## 참고 명령어

```bash
docker compose logs -f app
docker compose logs -f db
docker exec -it <container_id_or_name> sh
docker inspect <container>
docker network ls
docker volume ls
docker volume inspect <volume>
```

## 힌트 (막히면 펼치기)

<details>
<summary>힌트 1: 2번에서 curl이 실패할 때</summary>

`docker compose ps`로 상태 확인 — `Up`이고 `PORTS`에 `0.0.0.0:8000->8000/tcp`도
제대로 보이는데도 호스트에서 curl이 안 된다면, 포트 매핑 문제가 아니라 **앱이 어느
주소에서 듣고 있는지**가 문제입니다. `127.0.0.1`은 "이 네트워크 네임스페이스
안에서만" 접근 가능하다는 뜻입니다.
</details>

<details>
<summary>힌트 2: 4번에서 /db-health가 계속 실패할 때</summary>

에러의 `db_host` 값을 확인하세요. 컨테이너끼리 통신할 땐 `localhost`가 아닙니다.
compose.yml의 `environment`를 다시 볼 것.
</details>

<details>
<summary>힌트 3: 7번에서 재시작하면 데이터가 사라질 때</summary>

`docker volume ls`로 보면 볼륨이 이미 만들어져 있고 `db` 서비스에도 `volumes:`가
붙어 있을 수 있습니다. 그런데도 데이터가 사라진다면 마운트 "경로" 자체를 의심할
것 — postgres 공식 이미지가 실제로 데이터를 쓰는 경로가 정확히 무엇인지 이미지
문서나 `docker exec -it <container> sh -c "ls -la /var/lib/postgresql"`로 직접
확인해볼 것.
</details>
