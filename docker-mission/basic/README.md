# Docker 트러블슈팅 — Level 1 (기본)

FastAPI + PostgreSQL 앱. 문제가 3군데 심어져 있음. 로그와 명령어로 직접 찾아서 고칠 것.

통과하면 [advanced/](../advanced/README.md)로.

## AI 도구

써도 됨. 리뷰 때 "왜 그게 원인이고 왜 그 수정이 맞는지" 본인 말로 설명 못하면 통과 안 됨.

## 목표

```bash
docker compose up -d --build
curl http://localhost:8000/health
curl http://localhost:8000/db-health
curl -X POST "http://localhost:8000/notes?content=hello"
curl http://localhost:8000/notes
```

재시작 후에도 데이터가 남아있어야 함:

```bash
docker compose down
docker compose up -d
curl http://localhost:8000/notes
```

셀프 체크(통과해도 리뷰 때 설명은 따로 준비):

```bash
../check.sh basic       # Git Bash / WSL / macOS / Linux
../check.ps1 basic      # Windows PowerShell
```

## 규칙

1. 버그는 3개, 순서대로 나타날 가능성이 높음.
2. 코드부터 뜯어고치지 말고 로그를 먼저 읽을 것.
3. 막히면 아래 명령어와 힌트만 참고하고, 검색은 최대한 나중에.

## 쓸 수 있는 명령어

```bash
docker compose up -d --build
docker compose ps
docker compose logs -f app
docker compose logs -f db
docker exec -it <container_id_or_name> sh
docker inspect <container>
docker network ls
docker volume ls
```

## 힌트 (막히면 순서대로)

<details>
<summary>힌트 1: curl로 접속이 안 될 때</summary>

`docker compose ps`로 상태 확인. `Up`인데도 안 되면 컨테이너 내부 실제 포트와
compose.yml의 포트 매핑을 비교. `docker compose logs app`에서 uvicorn이 어느 포트로
떴는지가 첫 단서.
</details>

<details>
<summary>힌트 2: /db-health가 계속 실패할 때</summary>

에러의 `db_host` 값 확인. 컨테이너끼리 통신할 땐 `localhost`가 아님. compose.yml의
`environment`를 다시 볼 것.
</details>

<details>
<summary>힌트 3: 재시작하면 데이터가 사라질 때</summary>

컨테이너를 내렸다 올렸는데 데이터가 사라지면 데이터가 컨테이너 안에만 있다는 뜻.
`db` 서비스에 무엇을 붙여야 하는지 생각해볼 것.
</details>
