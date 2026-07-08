# Docker Level 1

FastAPI + PostgreSQL 앱을 Docker Compose로 기동하면서 컨테이너 네트워크 바인딩,
서비스 디스커버리, 볼륨을 통한 데이터 영속성을 다룹니다. 버그 3개가 심어져
있습니다 — 각 단계에서 막히면 그 자리에서 직접 원인을 찾아 고치고 넘어가세요.

완료 후 [Level 2](../level2/README.md)로 진행하세요.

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
cd mission/docker/level1
docker compose up -d --build
docker compose ps
```

`app`과 `db` 모두 `Up` 상태인지 확인합니다.

### 2. 헬스체크 확인

```bash
curl http://localhost:8080/health
```

실패한다면 원인을 직접 찾아 고치세요. 고치고 나서 **왜 실패했는지, 무엇을
고쳤는지** 설명할 수 있어야 합니다. (막히면 힌트 1 참고)

### 3. 원인 수정 후 재확인

```bash
docker compose up -d --build
curl http://localhost:8080/health
```

성공할 때까지 2~3번을 반복하세요.

### 4. DB 연결 확인

```bash
curl http://localhost:8080/db-health
```

`db_status`가 `failed`라면 응답에 같이 찍히는 `db_host` 값을 보고 원인을 찾아
고치세요. 무엇이 문제였는지 설명할 수 있어야 합니다. (막히면 힌트 2 참고)

### 5. 원인 수정 후 재확인

`compose.yml`을 고쳤다면 변경 사항이 컨테이너에 반영되도록 재기동한 뒤 확인합니다.

```bash
docker compose up -d
curl http://localhost:8080/db-health
```

### 6. 데이터 생성 및 조회

```bash
curl -X POST "http://localhost:8080/notes?content=hello"
curl http://localhost:8080/notes
```

### 7. 재시작 후 데이터 유지 확인

```bash
docker compose down
docker compose up -d
curl http://localhost:8080/notes
```

방금 만든 노트가 사라졌다면 원인을 찾아 고치세요. 볼륨이 이미 선언돼 있어도
사라질 수 있다는 점에 유의하세요. (막히면 힌트 3 참고)

### 8. 원인 수정 후 재확인

마운트 경로를 고쳤다면 다시 적용합니다.

```bash
docker compose down -v
docker compose up -d --build
curl -X POST "http://localhost:8080/notes?content=hello2"
docker compose down
docker compose up -d
curl http://localhost:8080/notes
```

새로 만든 노트가 재시작 후에도 유지되는지 확인합니다.

## 셀프 체크

```bash
../check.sh level1       # Git Bash / WSL / macOS / Linux
../check.ps1 level1      # Windows PowerShell
```

셀프 체크 스크립트가 내부적으로 `down`/`up`을 다시 실행하며 자체적으로
컨테이너와 볼륨을 만듭니다. 통과해도, 리뷰 때 각 버그의 원인과 수정 이유를 본인
말로 설명할 수 있어야 합니다.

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
docker network ls
docker volume ls
docker volume inspect <volume>
```

## 힌트 (막히면 순서대로 펼치기)

<details>
<summary>힌트 1: 2번에서 curl이 실패할 때</summary>

`docker compose ps`로 포트 매핑이 정상인지 먼저 확인하세요. 매핑이 정상인데도
안 된다면, 포트 번호가 아니라 앱이 어느 네트워크 인터페이스에서 요청을 듣고
있는지가 문제일 수 있습니다. 컨테이너 안에서 직접 같은 요청을 실행해보고
호스트에서의 결과와 비교해보세요. 결과가 다르다면 `app/Dockerfile`에서 uvicorn을
어떻게 띄우는지 확인해보세요.
</details>

<details>
<summary>힌트 2: 4번에서 /db-health가 계속 실패할 때</summary>

응답의 `db_host` 값이 정확히 무엇을 가리키는지 생각해보세요. Docker Compose가
만드는 네트워크 안에서 컨테이너들이 서로를 이름으로 찾을 수 있다는 걸 문서에서
찾아보고, 지금 설정된 값과 비교해보세요.
</details>

<details>
<summary>힌트 3: 7번에서 재시작하면 데이터가 사라질 때</summary>

`docker volume ls`와 `compose.yml`을 보고 볼륨이 이미 선언돼 있는지 확인하세요.
선언돼 있는데도 사라진다면, 그 볼륨이 마운트된 경로가 postgres 공식 이미지가
실제로 데이터를 쓰는 경로와 정확히 일치하는지 비교해보세요.
</details>
