# Git Level 1

커밋, 브랜치, HEAD의 관계를 실습하며 브랜치를 만들고 옮겨 다니는 방법을 연습합니다.

완료 후 [Level 2](../level2/README.md)로 진행하세요.

## 학습 목표

- 브랜치가 커밋을 가리키는 가벼운 포인터일 뿐이라는 것을 이해합니다.
- `git branch`(생성만)와 `git checkout -b`(생성과 동시에 이동)의 차이를 이해합니다.
- `git branch -d`와 `-D`의 차이, 그리고 그 차이가 왜 안전장치인지 이해합니다.
- HEAD가 무엇을 가리키는지, "detached HEAD" 상태가 왜 발생하고 왜 주의해야 하는지
  이해합니다.

## 실습

모든 명령은 이 폴더(`mission/git/level1/`)에서 실행합니다. 실습용 저장소는
`workspace/` 안에 만듭니다 (이미 `.gitignore` 처리되어 있어 커밋되지 않습니다).

### 1. 저장소 초기화

```bash
mkdir -p workspace && cd workspace
git init
echo "step1" > notes.txt
git add notes.txt
git commit -m "init"
```

### 2. 브랜치 생성 (이동 없이)

```bash
git branch feature/login
git branch
```

`git branch <이름>`은 브랜치를 만들기만 하고 이동은 시키지 않습니다. 현재 브랜치가
여전히 `main`인지 확인하고, 왜 브랜치를 만들었는데 자동으로 옮겨지지 않는지
설명하세요.

### 3. 브랜치로 이동해서 커밋 추가

```bash
git checkout feature/login
echo "login form" >> notes.txt
git commit -am "add login form"
git log --oneline --graph --all
```

`main`과 `feature/login`이 각각 다른 커밋을 가리키는지 확인하세요.

### 4. 생성과 동시에 이동

```bash
git checkout main
git checkout -b feature/signup
echo "signup form" >> notes.txt
git commit -am "add signup form"
git branch -vv
```

`git branch -vv`로 각 브랜치가 가리키는 커밋을 비교하세요. 2번(`git branch`)과
지금(`git checkout -b`)이 실제로 어떤 차이가 있는 명령인지 설명하세요.

### 5. 브랜치 삭제

```bash
git checkout main
git branch -d feature/login
```

`feature/login`은 아직 `main`에 병합된 적이 없어서 삭제가 거부됩니다. 에러 메시지를
읽고 `-d`가 왜 거부했는지 설명하세요.

```bash
git branch -D feature/login
git branch
```

이번엔 강제로 삭제됩니다. `-d`와 `-D`의 차이, 그리고 이 차이가 실무에서 왜
안전장치 역할을 하는지 설명하세요.

### 6. 특정 커밋으로 이동 (detached HEAD)

```bash
git log --oneline feature/signup
```

위 출력에서 커밋 해시를 하나 복사한 뒤:

```bash
git checkout <복사한 해시>
git status
```

브랜치 이름이 아니라 해시로 체크아웃하면 "detached HEAD" 상태가 됩니다. `git status`
메시지를 읽고 이 상태가 브랜치에 있는 것과 뭐가 다른지 설명하세요.

```bash
echo "temp change" >> notes.txt
git commit -am "detached commit"
git checkout main
git log --oneline --all --graph
```

`main`으로 돌아온 뒤 방금 만든 커밋이 그래프에 어떻게 보이는지(어느 브랜치에도
속하지 않음) 확인하고, 이 상태로 두면 이 커밋이 나중에 사라질 수도 있는 이유를
설명하세요.

## 셀프 체크

6번을 마치면 `workspace` 안에 있습니다. `level1/`로 돌아온 뒤 실행하세요.

```bash
cd ..
../check.sh level1       # Git Bash / WSL / macOS / Linux
```

## 정리

셀프 체크까지 끝난 뒤 workspace를 정리하고 저장소 루트로 돌아옵니다.

```bash
rm -rf workspace
cd ../../..
```

## 참고 명령어

```bash
git status
git log --oneline --graph --all
git branch -vv
git checkout
git reflog
```

## 힌트 (막히면 펼치기)

<details>
<summary>힌트 1: 2번에서 브랜치가 왜 안 옮겨지는지 헷갈릴 때</summary>

`git branch <이름>`은 새 포인터(브랜치)를 현재 커밋에 만들기만 하는 명령입니다.
"만들기"와 "이동하기"는 별개의 동작이고, 이동까지 하려면 `git checkout <이름>`이
따로 필요합니다. `git checkout -b <이름>`은 이 둘을 한 번에 합친 단축 명령입니다.
(최신 Git에는 `git switch`/`git switch -c`라는 이름으로 같은 일을 하는 명령도
있습니다 — 기능은 같습니다.)
</details>

<details>
<summary>힌트 2: 5번에서 -d가 거부되는 이유가 헷갈릴 때</summary>

`git branch -d`는 삭제하려는 브랜치의 커밋이 현재 브랜치(또는 다른 브랜치)에
이미 포함돼 있을 때만 삭제를 허용합니다 — 즉, 그 브랜치에만 있던 작업이 사라질
위험이 없을 때만. `feature/login`의 커밋은 아직 `main`에 병합되지 않았으므로 안전
장치가 작동해 거부합니다. `-D`는 이 확인을 건너뛰고 강제로 삭제합니다.
</details>

<details>
<summary>힌트 3: 6번에서 detached HEAD가 왜 위험한지 헷갈릴 때</summary>

브랜치는 커밋 하나를 가리키는 이름표입니다. 해시로 직접 체크아웃하면 이름표 없이
그 커밋을 보고 있는 상태(detached HEAD)가 되고, 여기서 새 커밋을 만들어도 그
커밋을 가리키는 브랜치가 없습니다. 다른 브랜치로 옮겨가면 그 커밋은 어떤 브랜치
그래프에도 안 보이게 되고, 당장은 `git reflog`로 찾을 수 있지만 일정 시간이
지나면 Git의 가비지 컬렉션 대상이 될 수 있습니다. 계속 작업할 커밋이라면 반드시
`git checkout -b <새 브랜치 이름>`으로 브랜치를 만들어 붙잡아 둬야 합니다.
</details>
