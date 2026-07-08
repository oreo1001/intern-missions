# Git Level 2

태그로 릴리즈 시점을 표시하는 방법을 연습하고, "fork"가 실제로는 원격 저장소를
하나 더 다루는 것뿐이라는 걸 로컬에서 흉내내며 이해합니다. 실제 GitHub 계정은
필요 없습니다.

Level 1을 완료한 뒤 진행하세요. 완료 후 [Level 3](../level3/README.md)로
진행하세요.

## 학습 목표

- lightweight 태그와 annotated 태그의 차이, 릴리즈에는 왜 annotated를 권장하는지
  이해합니다.
- `git clone`, `remote`(origin/upstream) 개념을 이해합니다.
- "fork"가 Git 자체의 명령이 아니라 GitHub 같은 호스팅 서비스가 제공하는 "서버 쪽
  복사" 기능이며, 그 밑바탕은 결국 원격 저장소를 하나 더 clone해서 다루는 것이라는
  걸 이해합니다.
- fork를 원본(upstream)과 동기화하는 방법을 이해합니다.

## 실습

모든 명령은 이 폴더(`mission/git/level2/`)에서 실행합니다. 실습용 저장소는
`workspace/` 안에 만듭니다 (이미 `.gitignore` 처리되어 있어 커밋되지 않습니다).

### 1. 원본 프로젝트 저장소 만들기

```bash
mkdir -p workspace/project && cd workspace/project
git init
echo "v1" > app.txt
git add app.txt
git commit -m "initial release candidate"
```

### 2. 태그로 릴리즈 표시

```bash
git tag v0.1.0
git tag -a v0.2.0 -m "첫 정식 릴리즈"
git tag
git show v0.1.0
git show v0.2.0
```

`git show` 출력을 비교하세요. `v0.2.0`에는 있고 `v0.1.0`에는 없는 정보(작성자,
날짜, 메시지)가 뭔지 확인하고, 왜 릴리즈 태그에는 annotated 방식을 권장하는지
설명하세요.

### 3. Fork 시뮬레이션

```bash
cd ..
git clone project my-fork
cd my-fork
git remote add upstream ../project
git remote -v
```

실제 GitHub에서 "Fork" 버튼을 누르면 서버에 저장소 복사본이 하나 더 생기고, 그걸
로컬로 clone한 뒤 원본 저장소를 `upstream`이라는 이름으로 추가하는 게 표준
워크플로우입니다. 지금 만든 구조에서 `project`와 `my-fork`가 각각 무엇에
대응하는지 설명하세요.

### 4. 원본이 그 사이에 앞서나간 상황

```bash
cd ../project
echo "update from upstream" >> app.txt
git commit -am "upstream update"
```

(실제였다면 다른 동료가 원본 저장소에 올린 커밋이라고 생각하세요.)

### 5. Fork를 원본과 동기화

```bash
cd ../my-fork
git fetch upstream
git log --oneline upstream/main
git merge upstream/main
```

`origin`이 아니라 `upstream`을 fetch했다는 점을 확인하고, fork가 원본보다
뒤처졌을 때 왜 이 과정이 필요한지 설명하세요.

### 6. Fork에서 기여하고 반영되는 것까지

```bash
echo "my feature" >> app.txt
git commit -am "feat: my contribution"

cd ../project
git pull ../my-fork main --no-edit
cat app.txt
```

실제로는 GitHub에서 fork 쪽 브랜치로 Pull Request를 열고, 리뷰를 거쳐 원본
저장소 관리자가 머지합니다. 방금 한 것은 그 결과(코드가 원본에 반영됨)만 로컬에서
흉내낸 것입니다. 이 방식과 실제 PR 워크플로우 사이에 빠진 게 무엇인지(리뷰, CI,
변경 이력 확인 등) 설명하세요.

## 셀프 체크

6번을 마치면 `workspace/project` 안에 있습니다. `level2/`로 돌아온 뒤 실행하세요.

```bash
cd ../..
../check.sh level2       # Git Bash / WSL / macOS / Linux
```

## 정리

셀프 체크까지 끝난 뒤 workspace를 정리하고 저장소 루트로 돌아옵니다.

```bash
rm -rf workspace
cd ../../..
```

## 참고 명령어

```bash
git tag
git show <tag>
git remote -v
git log --oneline --graph --all
git fetch <remote>
```

## 힌트 (막히면 펼치기)

<details>
<summary>힌트 1: 2번에서 lightweight와 annotated 태그 차이가 헷갈릴 때</summary>

lightweight 태그(`git tag v0.1.0`)는 그냥 특정 커밋을 가리키는 이름표 하나일
뿐입니다. annotated 태그(`git tag -a ... -m ...`)는 태그를 만든 사람, 날짜,
메시지가 담긴 별도의 Git 객체입니다. 릴리즈처럼 "누가 언제 왜 이 버전을
태깅했는지" 기록이 필요한 경우엔 annotated를 씁니다.
</details>

<details>
<summary>힌트 2: 3번에서 fork와 clone의 차이가 헷갈릴 때</summary>

`git clone` 자체는 Git 명령이지만 "fork"는 아닙니다. fork는 GitHub/GitLab 같은
호스팅 서비스가 제공하는 기능으로, 서버 쪽에 저장소를 복사해주는 것뿐입니다.
그 이후에는 그냥 그 복사본을 `git clone`하고, 원본 저장소를 `upstream`이라는
이름의 원격으로 추가해서 쓰는 평범한 Git 워크플로우입니다. `origin`은 관례상
"내가 clone해온 곳"(여기선 내 fork), `upstream`은 "원본 프로젝트"를 가리킬 때
씁니다 — 강제 규칙이 아니라 관례입니다.
</details>

<details>
<summary>힌트 3: 5번에서 fetch와 merge가 왜 둘 다 필요한지 헷갈릴 때</summary>

`git fetch upstream`은 원본 저장소의 최신 커밋을 내 로컬로 받아오기만 하고,
내가 지금 보고 있는 브랜치(`main`)에는 아무 영향을 주지 않습니다. 받아온
`upstream/main`을 내 `main`에 실제로 합치려면 `git merge upstream/main`(또는
`git rebase upstream/main`)이 따로 필요합니다. `git pull`은 이 두 단계를 한
번에 하는 단축 명령입니다.
</details>
