# Git Level 3

로컬 저장소를 하나 만들어 두 브랜치를 병합하면서, fast-forward 병합과 충돌이 나는
병합의 차이를 겪어보고, 잘못된 커밋을 되돌리는 두 가지 방법을 비교합니다.

Level 2를 완료한 뒤 진행하세요. 완료 후 리뷰 때 각 단계에서 무슨 일이 있었는지
본인 말로 설명할 수 있어야 합니다.

## 학습 목표

- fast-forward 병합과 충돌이 나는(3-way) 병합의 차이를 이해합니다.
- merge conflict 마커(`<<<<<<<`, `=======`, `>>>>>>>`)를 읽고 해결하는 방법을 이해합니다.
- `git revert`와 `git reset --hard`가 각각 무엇을 하는지, 왜 상황에 따라 써야 할 방법이
  다른지 이해합니다.

## 실습

모든 명령은 이 폴더(`mission/git/level3/`)에서 실행합니다. 실습용 저장소는
`workspace/` 안에 만듭니다 (이미 `.gitignore` 처리되어 있어 커밋되지 않습니다).

### 1. 저장소 초기화

```bash
mkdir -p workspace && cd workspace
git init
echo "line1" > notes.txt
git add notes.txt
git commit -m "init"
```

### 2. 브랜치 두 개 분기

```bash
git checkout -b feature/a
echo "from A" >> notes.txt
git commit -am "edit from feature/a"

git checkout main
git checkout -b feature/b
echo "from B" >> notes.txt
git commit -am "edit from feature/b"
```

두 브랜치 모두 `notes.txt`의 같은 줄 근처를 건드렸다는 점에 유의하세요.

### 3. 첫 번째 병합

```bash
git checkout main
git merge feature/a
git log --oneline --graph --all
```

`main`이 `feature/a`를 분기한 이후로 한 번도 움직이지 않았다면 이 병합은 별도의
merge 커밋 없이 처리됩니다. `git log` 그래프에서 커밋이 두 부모를 갖는 병합 커밋이
생겼는지 확인하고, 왜 이런 병합 방식이 가능했는지 설명하세요.

### 4. 두 번째 병합 (충돌 발생)

```bash
git merge feature/b
```

이번엔 실패하며 충돌이 납니다. `git status`와 `notes.txt` 내용을 확인하세요.
`<<<<<<<`, `=======`, `>>>>>>>` 마커가 각각 무엇을 구분하는지, 그리고 3번과 달리
이번 병합은 왜 자동으로 처리되지 않았는지 설명하세요.

### 5. 충돌 해결

`notes.txt`를 원하는 내용으로 정리한 뒤 커밋합니다.

```bash
git add notes.txt
git commit
```

```bash
git log --oneline --graph --all
```

이번 병합 커밋은 3번과 달리 부모가 몇 개인지 확인하세요.

### 6. 되돌리기 연습

실수로 파일을 비우는 커밋을 만듭니다.

```bash
echo -n "" > notes.txt
git commit -am "oops: 실수로 내용을 지움"
```

이 커밋을 `git revert`로 되돌립니다.

```bash
git revert HEAD --no-edit
cat notes.txt
git log --oneline
```

`revert`가 새 커밋을 추가해서 되돌리는 방식이라는 걸 히스토리에서 확인하고,
`git reset --hard HEAD~1`로 같은 목적을 달성했다면 히스토리가 어떻게 달라졌을지,
그리고 이 커밋을 이미 원격에 push한 상태였다면 왜 `reset --hard`가 위험한지
설명하세요. (실제로 `reset --hard`를 실행할 필요는 없습니다 — 생각만 해보세요.)

## 셀프 체크

6번을 마치면 `workspace` 안에 있습니다. `level3/`로 돌아온 뒤 실행하세요.

```bash
cd ..
../check.sh level3       # Git Bash / WSL / macOS / Linux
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
git diff
git reflog
```

## 힌트 (막히면 펼치기)

<details>
<summary>힌트 1: 3번에서 병합 커밋이 안 보일 때</summary>

`feature/a`를 분기한 뒤 `main`에 새 커밋이 하나도 없었다면, git은 그냥 `main`의
포인터를 `feature/a`가 가리키는 커밋으로 옮기기만 합니다(fast-forward). 합칠
내용이 서로 다른 두 갈래가 아니라 "한쪽이 다른 쪽을 그대로 앞서가는" 상황이라
병합 커밋 자체가 필요 없습니다.
</details>

<details>
<summary>힌트 2: 4번에서 충돌 마커가 헷갈릴 때</summary>

`<<<<<<< HEAD`부터 `=======`까지는 현재 체크아웃된 브랜치(`main`, 즉 `feature/a`가
반영된 상태)의 내용이고, `=======`부터 `>>>>>>> feature/b`까지는 합치려는 브랜치의
내용입니다. 둘 중 하나를 고르거나 둘을 합친 내용으로 직접 편집한 뒤 마커 3줄을
전부 지우세요.
</details>

<details>
<summary>힌트 3: revert와 reset의 차이가 헷갈릴 때</summary>

`git revert`는 지정한 커밋의 변경을 취소하는 **새 커밋을 추가**합니다 — 히스토리가
그대로 남고, 이미 push된 브랜치에서도 안전합니다. `git reset --hard`는 브랜치
포인터 자체를 과거로 옮기고 그 뒤 커밋들을 히스토리에서 없앱니다 — 로컬에서
아직 아무도 안 받아간 실수를 정리할 때는 편하지만, 이미 push해서 다른 사람이
받아간 커밋에 쓰면 그 사람들과 히스토리가 어긋납니다. 실수로 `reset --hard`를
했다면 `git reflog`에 남은 기록으로 되돌릴 수 있는 경우가 많습니다.
</details>
