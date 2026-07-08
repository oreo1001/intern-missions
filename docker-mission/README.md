# Docker 트러블슈팅 미션

FastAPI + PostgreSQL 앱으로 Docker / Docker Compose를 실습합니다. 단계마다
명령어를 실행하고, 결과를 관찰하고, 왜 그런 결과가 나왔는지 직접 설명하는
방식으로 진행합니다.

## 진행 순서

0. [환경설정](SETUP.md) — Docker 설치. AWS 계정 필요 없음.
1. [week1/](week1/README.md) — Level 1. 컨테이너 네트워크 바인딩 / 서비스
   디스커버리 / 볼륨과 데이터 영속성.
2. [week2/](week2/README.md) — Level 2. healthcheck / 시크릿 관리 / 최소 노출
   원칙 / 빌드 캐시. Level 1 완료 후 진행.

레벨마다 독립된 `compose.yml`/`app/`을 가짐 (포트가 겹치니 동시에 띄우지 말 것).

## 셀프 체크

```bash
./check.sh week1       # Git Bash / WSL / macOS / Linux
./check.sh week2

./check.ps1 week1      # Windows PowerShell
./check.ps1 week2
```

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
