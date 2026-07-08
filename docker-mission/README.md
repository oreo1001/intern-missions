# Docker 트러블슈팅 미션

FastAPI + PostgreSQL 앱에 문제를 심어놓고 로그와 설정만 보고 고치는 실습. 정답은 안
알려주니 `docker compose logs`, `docker compose ps`, `docker inspect`로 직접 원인을
좁혀갈 것.

## 진행 순서

0. [환경설정](SETUP.md) — Docker 설치. AWS 계정 필요 없음.
1. [week1/](week1/README.md) — Level 1. 포트 불일치 / DB_HOST 오설정 / volume 누락, 3개.
2. [week2/](week2/README.md) — Level 2. healthcheck / 시크릿 관리 / 불필요한 포트
   노출 / 빌드 캐시, 4개. Level 1 통과 후 진행.

레벨마다 독립된 `compose.yml`/`app/`을 가짐 (포트가 겹치니 동시에 띄우지 말 것).

## AI 도구

써도 됨. 다만 리뷰 때 "왜 그게 원인이고 왜 그 수정이 맞는지"를 본인 말로 설명 못하면
통과 안 됨.

## 셀프 체크

```bash
./check.sh week1       # Git Bash / WSL / macOS / Linux
./check.sh week2

./check.ps1 week1      # Windows PowerShell
./check.ps1 week2
```

통과해도 리뷰 때 설명은 별도로 준비할 것.

## 규칙

1. 버그 개수는 고정 (Level 1: 3개, Level 2: 4개).
2. 코드부터 뜯어고치지 말고 로그를 먼저 읽을 것.
3. 막히면 각 README의 힌트만 보고, 검색은 최대한 나중에.

## 웹사이트로 보기

이 폴더는 저장소 루트의 `mkdocs.yml`(`docs_dir: docker-mission`)을 통해
[MkDocs](https://www.mkdocs.org/) + [Material](https://squidfunk.github.io/mkdocs-material/)
사이트로도 빌드됨. README들을 그대로 참조하므로(복사본 없음) 문서를 고치면 사이트에도 바로
반영됨. `ANSWER-KEY.md`, 스크립트, `app/` 소스 등은 `mkdocs.yml`의 `exclude_docs` 설정으로
사이트에서 항상 제외됨.

```bash
# 저장소 루트(intern-missions/)에서
pip install -r requirements-docs.txt
mkdocs serve       # http://127.0.0.1:8000, 저장할 때마다 자동 새로고침
mkdocs build       # 정적 site/ 폴더로 빌드 (배포용)
mkdocs gh-deploy   # GitHub Pages로 바로 배포 (git 저장소일 때만)
```

## 구조

```
intern-missions/
├── mkdocs.yml / requirements-docs.txt   (사이트, docs_dir: docker-mission)
└── docker-mission/
    ├── README.md
    ├── SETUP.md
    ├── check.sh / check.ps1
    ├── week1/       (Level 1)
    └── week2/       (Level 2)
```
