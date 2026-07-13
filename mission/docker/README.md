# Docker 트러블슈팅 미션

FastAPI + PostgreSQL 앱으로 Docker / Docker Compose를 실습합니다. 단계마다
명령어를 실행하고, 결과를 관찰하고, 왜 그런 결과가 나왔는지 직접 설명하는
방식으로 진행합니다.

## 진행 순서

0. [환경설정](SETUP.md) — Docker 설치. AWS 계정 필요 없음.
0. [개념 가이드](GUIDE.md) — 실습 전에 이미지/컨테이너/Compose 같은 기본 개념을
   먼저 훑어보세요.
1. [level1/](level1/README.md) — Level 1. 컨테이너 네트워크 바인딩 / 서비스
   디스커버리 / 볼륨과 데이터 영속성.
2. [level2/](level2/README.md) — Level 2. healthcheck / 시크릿 관리 / 최소 노출
   원칙 / 빌드 캐시. Level 1 완료 후 진행.

레벨마다 독립된 `compose.yml`/`app/`을 가짐 (포트가 겹치니 동시에 띄우지 말 것).

## 셀프 체크

```bash
./check.sh level1       # Git Bash / WSL / macOS / Linux
./check.sh level2

./check.ps1 level1      # Windows PowerShell
./check.ps1 level2
```

## 웹사이트로 보기

이 폴더는 저장소 루트의 `mkdocs.yml`(`docs_dir: mission`)을 통해 다른 미션들과 함께
하나의 [MkDocs](https://www.mkdocs.org/) 사이트로 빌드됨. 로컬 미리보기/배포/설정
설명은 저장소 루트의 `CONTRIBUTING.md` 참고 (GitHub에서 이 저장소를 볼 때 최상위
폴더에 있음).

## 구조

```
mission/docker/
├── README.md
├── SETUP.md
├── GUIDE.md
├── check.sh / check.ps1
├── level1/       (Level 1)
└── level2/       (Level 2)
```
