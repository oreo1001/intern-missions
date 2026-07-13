# Git 실습 미션

로컬 저장소 하나를 직접 만들어가며 브랜치, 태그, fork/원격, 병합과 되돌리기를
연습합니다. 실제 GitHub 계정이나 원격 서버는 필요 없습니다.

## 진행 순서

0. [환경설정](SETUP.md) — Git 설치 및 사용자 정보 확인.
0. [개념 가이드](GUIDE.md) — 실습 전에 커밋/브랜치/원격 같은 기본 개념을 먼저
   훑어보세요.
1. [level1/](level1/README.md) — Level 1. 브랜치 생성/이동, `-d`와 `-D`, detached HEAD.
2. [level2/](level2/README.md) — Level 2. 태그(릴리즈), fork/원격 개념. Level 1 완료 후 진행.
3. [level3/](level3/README.md) — Level 3. merge conflict 해결, reset과 revert의 차이.
   Level 2 완료 후 진행.

## 셀프 체크

```bash
./check.sh level1       # Git Bash / WSL / macOS / Linux
./check.sh level2
./check.sh level3
```
