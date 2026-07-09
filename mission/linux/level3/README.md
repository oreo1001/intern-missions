# Linux Level 3

이번엔 컨테이너 두 대입니다: `workstation`(내 작업 환경)과 `server`(SSH로 접속할
원격 서버). `workstation`에 있는 프로젝트를 백업해서 `server`로 옮기고, 권한
문제를 해결하고, 오래된 백업을 정리합니다.

Level 2를 완료한 뒤 진행하세요.

## 학습 목표

- 지금 명령을 어느 쪽(로컬 `workstation` vs 원격 `server`)에서 실행하고 있는지
  구분해서 생각합니다.
- `ssh-keygen`/`ssh-copy-id`로 키 기반 인증을 설정하고, 왜 매번 비밀번호를 치지
  않아도 되는지 이해합니다.
- `tar --exclude`로 불필요한 파일을 뺀 백업을 만듭니다.
- `scp`로 파일을 전송하고, `Permission denied`가 나면 `ls -la`로 원인을 좁혀
  `chown`/`sudo`로 해결합니다.
- `diff`로 "전송했다"가 아니라 "전송한 내용이 원본과 같다"까지 확인하는 습관을
  들입니다.
- `ls -lt`로 최신순을 확인한 뒤, 지울 파일을 이름으로 정확히 지정해서 정리하는
  습관을 들입니다.

## 실습

### 1. 컨테이너 기동 및 진입

```bash
cd mission/linux/level3
docker compose up -d --build
docker compose exec workstation bash
```

이후 "workstation에서" / "server에서"라고 표시된 부분을 구분해서 실행하세요.

### 2. 첫 접속 (비밀번호)

workstation에서:

```bash
ssh intern@server
```

비밀번호는 `intern1234`입니다. 접속되면 확인하세요.

```bash
whoami
exit
```

### 3. 키 생성 (workstation에서)

```bash
ssh-keygen -t ed25519
```

경로/패스프레이즈를 묻는 프롬프트는 전부 엔터로 넘어가면 기본값으로
생성됩니다.

### 4. 서버에 공개키 등록 (workstation에서)

```bash
ssh-copy-id intern@server
```

비밀번호(`intern1234`)를 마지막으로 한 번 더 입력합니다. (막히면 힌트 1 참고)

### 5. 비밀번호 없이 접속 확인 (workstation에서)

```bash
ssh intern@server whoami
```

비밀번호를 묻지 않고 바로 결과가 나오면 성공입니다.

### 6. 백업 압축 (workstation에서)

```bash
cd ~
ls project/
tar -czvf project.tar.gz --exclude=build_cache project/
```

`build_cache/`는 다시 만들 수 있는 캐시라서 백업에서 뺐습니다. 확인하세요.

```bash
tar -tzf project.tar.gz
```

목록에 `build_cache`가 없어야 합니다.

### 7. 서버로 전송 (workstation에서)

```bash
scp project.tar.gz intern@server:/tmp/
```

### 8. 서버에서 압축 해제 시도

```bash
ssh intern@server
tar -xzvf /tmp/project.tar.gz -C /opt/app
```

`Permission denied`가 발생합니다. (막히면 힌트 2 참고)

### 9. 원인 파악 및 수정 (server에서)

```bash
ls -la /opt/
```

`/opt/app`의 소유자와 권한을 확인하세요. 원인을 찾았다면 고치세요.

```bash
sudo chown intern:intern /opt/app
```

다시 압축을 해제합니다.

```bash
tar -xzvf /tmp/project.tar.gz -C /opt/app
find /opt/app -type f
exit
```

### 10. 전송 내용 확인 (workstation에서)

```bash
diff <(ssh intern@server cat /opt/app/project/notes.txt) project/notes.txt && echo "내용 동일함"
```

`diff`는 아무 출력이 없으면 두 내용이 같다는 뜻입니다. `<(...)`는 명령의 출력을
마치 파일인 것처럼 다룰 수 있게 해주는 문법이라, 굳이 원격 파일을 로컬로 먼저
받지 않아도 바로 비교할 수 있습니다.

### 11. 오래된 백업 정리 (workstation에서)

```bash
ssh intern@server 'ls -lt /tmp/*.tar.gz'
```

최신순으로 정렬됩니다. 방금 올린 `project.tar.gz`를 제외한 나머지 오래된
백업들을 **이름을 정확히 지정해서** 지우세요.

```bash
ssh intern@server 'rm -f /tmp/backup-2024-01-01.tar.gz /tmp/backup-2024-02-01.tar.gz /tmp/backup-2024-03-01.tar.gz'
ssh intern@server 'ls -lt /tmp/*.tar.gz'
```

`rm -f /tmp/*.tar.gz`처럼 한 번에 지웠다면 어떤 문제가 생겼을지, 그리고 왜 이번엔
파일명을 하나하나 지정했는지 설명할 수 있어야 합니다. (막히면 힌트 3 참고)

## 셀프 체크

```bash
exit                       # server/workstation 순서로 필요한 만큼
../check.sh level3         # Git Bash / WSL / macOS / Linux
../check.ps1 level3        # Windows PowerShell
```

셀프 체크는 지금 떠 있는 두 컨테이너 상태를 그대로 검사합니다. 통과해도, 리뷰
때 각 단계에서 왜 그 명령을 썼는지 본인 말로 설명할 수 있어야 합니다.

## 정리

셀프 체크까지 끝난 뒤 컨테이너를 정리하고 저장소 루트로 돌아옵니다.

```bash
docker compose down -v
cd ../../..
```

## 참고 명령어

```bash
rsync -avz project/ intern@server:/opt/app/project/   # scp와 달리 "달라진 것만" 다시 보냄
ls -la
whoami / id / hostname
find ~ -name "*.tar.gz"
```

## 힌트 (막히면 순서대로 펼치기)

<details>
<summary>힌트 1: 4번에서 ssh-copy-id가 잘 안 될 때</summary>

`ssh-copy-id`는 지정한 계정으로 한 번 로그인해서(그래서 비밀번호가 필요합니다)
방금 만든 공개키(`~/.ssh/id_ed25519.pub`)를 서버의
`~/.ssh/authorized_keys`에 추가해주는 명령입니다. 3번에서 키 생성 자체가
안 됐다면 `ls ~/.ssh/`로 `id_ed25519`/`id_ed25519.pub`가 있는지 먼저
확인하세요.
</details>

<details>
<summary>힌트 2: 8번에서 Permission denied가 날 때</summary>

`ls -la /opt/`에서 `app` 디렉터리 줄의 소유자(3번째 컬럼)와 권한 문자열을
확인하세요. 지금 로그인한 `intern` 계정이 그 디렉터리의 소유자도, 그룹도
아니라면 "그 외 사용자" 권한만 적용됩니다. 쓰기 권한이 없다면 압축을 풀 수
없습니다.
</details>

<details>
<summary>힌트 3: 11번에서 어떤 파일을 지워야 할지 헷갈릴 때</summary>

`ls -lt`는 수정 시각 기준 최신순으로 정렬해서 보여줍니다. 맨 위(가장 최근)에
있는 것이 방금 여러분이 올린 백업입니다. 그 아래에 있는, 이름에 지난 날짜가
찍힌 파일들만 골라서 지우세요. `rm -f` 뒤에 파일명을 여러 개 나열하면 그
파일들만 정확히 지워집니다.
</details>
