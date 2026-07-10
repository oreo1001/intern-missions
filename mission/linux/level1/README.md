# Linux Level 1

컨테이너 하나짜리 "가짜 서버"에 배포 스크립트가 하나 올라와 있는데 실행이 안 됩니다.
버그 3개가 심어져 있습니다 — 각 단계에서 막히면 그 자리에서 직접 원인을 찾아 고치고
넘어가세요.

완료 후 [Level 2](../level2/README.md)로 진행하세요.

## 학습 목표

- `pwd`/`cd`로 현재 위치를 파악하고, 절대 경로와 상대 경로를 구분합니다.
- 파일 실행 권한(`rwx`)이 무엇을 의미하는지, `chmod`로 어떻게 바꾸는지 이해합니다.
- `vi`로 최소한의 편집(삽입 모드 진입/탈출, 저장 후 종료)을 할 수 있습니다.
- `rm -f`를 와일드카드와 같이 쓸 때의 위험성을 이해하고, 지울 대상을 신중하게
  좁히는 습관을 들입니다.

## 실습

### 1. 컨테이너 기동 및 진입

```bash
cd mission/linux/level1
docker compose up -d --build
docker compose exec sandbox bash
```

이후 모든 명령은 컨테이너 안(`sandbox`)에서 실행합니다.

### 2. 배포 디렉터리 확인

```bash
cd ~/deploy
pwd
ls -la
```

`deploy.sh`, `app.conf`, 그리고 낯선 `.tmp` 파일 몇 개가 보일 것입니다. `ls -la`
결과의 맨 앞 권한 컬럼(`-rw-r--r--` 같은 문자열)이 각각 무엇을 의미하는지 확인하세요.

### 3. 배포 스크립트 실행 시도

```bash
./deploy.sh
```

`Permission denied`가 발생합니다. 2번에서 본 권한 컬럼과 비교해서 원인을 찾아
고치세요. (막히면 힌트 1 참고)

### 4. 원인 수정 후 재실행

3번에서 확인한 권한 문제를 스스로 고친 뒤 다시 실행하세요. (막히면 힌트 1 참고)

```bash
./deploy.sh
cat output.txt
```

이번엔 실행은 되지만 `output.txt`의 내용이 기대값인 `Hello, world!`와 다릅니다.
`app.conf`를 `vi`로 열어서 `GREETING` 값을 고치세요.

```bash
vi app.conf
```

`i`를 눌러 입력 모드로 들어가서 값을 고치고, `Esc`로 입력 모드를 빠져나온 뒤
`:wq`를 입력하고 엔터를 누르면 저장 후 종료됩니다. (막히면 힌트 2 참고)

### 5. 다시 실행해서 확인

```bash
./deploy.sh
cat output.txt
```

`output.txt`에 정확히 `Hello, world!`가 나오는지 확인하세요.

### 6. 임시 파일 정리

```bash
ls -la
```

`.tmp`로 끝나는 파일들은 배포와 관계없는 임시 파일입니다. 이것만 골라서
지우세요.

```bash
rm -f *.tmp
ls -la
```

`deploy.sh`, `app.conf`, `output.txt`는 그대로 남아있는지 확인하세요. (막히면
힌트 3 참고)

> **주의**: `rm -f`는 확인 없이 바로 지웁니다. 특히 `*`처럼 넓은 와일드카드와
> 같이 쓰면 의도하지 않은 파일까지 지울 수 있습니다. 지우기 전에 `ls`로 무엇이
> 지워질지 먼저 눈으로 확인하는 습관을 들이세요.

## 셀프 체크

```bash
exit                      # 컨테이너에서 나가기
../check.sh level1        # Git Bash / WSL / macOS / Linux
../check.ps1 level1       # Windows PowerShell
```

셀프 체크는 지금 떠 있는 컨테이너 상태를 그대로 검사합니다 (컨테이너를 다시
만들지 않습니다). 통과해도, 리뷰 때 각 버그의 원인과 고친 이유를 본인 말로
설명할 수 있어야 합니다.

## 정리

셀프 체크까지 끝난 뒤 컨테이너를 정리하고 저장소 루트로 돌아옵니다.

```bash
docker compose down
cd ../../..
```

## 참고 명령어

```bash
pwd
cd -            # 바로 이전 디렉터리로 이동
ls -la
cat / less / head / tail
find . -name "*.tmp"
chmod 755 <파일>   # rwxr-xr-x
chmod 644 <파일>   # rw-r--r--
man <명령어>
history
```

## 힌트 (막히면 순서대로 펼치기)

<details>
<summary>힌트 1: 3번에서 Permission denied가 날 때</summary>

`ls -la` 결과에서 `deploy.sh` 줄의 맨 앞 문자열을 보세요. `x`(실행)가 어느
자리에도 없다면 실행 권한 자체가 없는 것입니다. `chmod +x <파일>`로 실행
권한을 추가할 수 있습니다. `chmod 755`처럼 숫자로 지정하는 방법도 있는데,
`7(rwx)`, `5(r-x)`, `5(r-x)`가 각각 소유자/그룹/그 외 사용자 권한이라는 것도
같이 알아두세요.
</details>

<details>
<summary>힌트 2: 4번에서 vi 조작이 헷갈릴 때</summary>

`vi`를 열면 기본적으로 "명령 모드"입니다. 이 상태에서 바로 타이핑하면 글자가
아니라 명령으로 해석됩니다. `i`를 눌러야 "입력 모드"로 바뀌고, 그때부터 타이핑한
내용이 실제로 파일에 들어갑니다. 다 고쳤으면 `Esc`로 입력 모드를 빠져나온 뒤
`:wq`(저장하고 종료) 또는 실수했다면 `:q!`(저장하지 않고 강제 종료)를
입력합니다.
</details>

<details>
<summary>힌트 3: 6번에서 뭘 지워야 할지 헷갈릴 때</summary>

`rm -f *.tmp`는 파일명이 `.tmp`로 **끝나는** 파일만 골라서 지웁니다.
`deploy.sh`, `app.conf`, `output.txt`는 `.tmp`로 끝나지 않으므로 영향받지
않습니다. 만약 `rm -f *`처럼 확장자 없이 전부를 뜻하는 패턴을 썼다면 이
파일들까지 전부 지워졌을 것입니다 — 삭제 명령은 항상 패턴을 좁혀서, 그리고
가능하면 먼저 `ls`로 미리 확인한 뒤에 실행하세요.
</details>
