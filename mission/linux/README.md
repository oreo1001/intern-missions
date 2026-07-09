# 리눅스 명령어 미션

Docker 컨테이너를 "가짜 우분투 서버"처럼 다루면서 실무에서 자주 쓰는 리눅스
명령어를 연습합니다. 실제 서버나 GPU 장비, AWS 계정은 필요 없습니다. 단계마다
심어진 문제 상황을 직접 진단하고 고치면서, 왜 그 명령어를 그렇게 써야 하는지
설명할 수 있는 것을 목표로 합니다.

## 진행 순서

0. [환경설정](SETUP.md) — Docker 설치 (Docker 미션과 동일).
1. [level1/](level1/README.md) — Level 1. 파일/디렉터리 기본기: 경로 이동,
   실행 권한, `vi` 편집, 안전한 `rm -f` 습관.
2. [level2/](level2/README.md) — Level 2. 장애 진단: 디스크/메모리 확인, 프로세스
   종료, 로그에서 에러 찾기. Level 1 완료 후 진행.
3. [level3/](level3/README.md) — Level 3. 서버 간 파일 전송: SSH 키 인증, `scp`,
   권한 문제 해결, 백업 정리. Level 2 완료 후 진행.

레벨마다 독립된 컨테이너를 가짐 (Level 3만 컨테이너 두 대 — `workstation` +
`server`).

## 셀프 체크

```bash
./check.sh level1       # Git Bash / WSL / macOS / Linux
./check.sh level2
./check.sh level3

./check.ps1 level1      # Windows PowerShell
./check.ps1 level2
./check.ps1 level3
```

> Docker 미션의 체크 스크립트와 달리, 이 스크립트는 컨테이너를 재시작하지
> 않고 지금 떠 있는 상태를 그대로 검사합니다. 실습 중 고친 내용(권한, 파일,
> 프로세스 상태)이 이미지가 아니라 실행 중인 컨테이너 안에만 있기 때문입니다.

## 웹사이트로 보기

이 폴더는 저장소 루트의 `mkdocs.yml`(`docs_dir: mission`)을 통해 다른 미션들과
함께 하나의 [MkDocs](https://www.mkdocs.org/) 사이트로 빌드됨. 로컬
미리보기/배포/설정 설명은 저장소 루트의 `CONTRIBUTING.md` 참고 (GitHub에서 이
저장소를 볼 때 최상위 폴더에 있음).

## 구조

```
mission/linux/
├── README.md
├── SETUP.md
├── check.sh / check.ps1
├── level1/       (Level 1 — 파일/권한/편집 기본기)
├── level2/       (Level 2 — 디스크/메모리/로그 진단)
└── level3/       (Level 3 — SSH/scp/백업, 컨테이너 2대)
```
