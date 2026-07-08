# 환경설정

이 미션은 AWS 계정도, 클라우드 리소스도 필요 없습니다. **Docker만 로컬에 설치되어 있으면
됩니다.** 아래 안내에 따라 설치하고, 맨 아래 확인 명령어까지 통과하면 준비 완료입니다.

## 1. Docker 설치

### Windows

1. [Docker Desktop](https://www.docker.com/products/docker-desktop/)를 다운로드해서 설치합니다.
2. 설치 중 **WSL 2 backend**를 사용하도록 안내가 나오면 그대로 따라갑니다 (WSL2가 없다면
   설치 프로그램이 자동으로 안내합니다).
3. 설치 후 Docker Desktop을 한 번 실행해서 정상적으로 뜨는지 확인합니다.

### macOS

1. [Docker Desktop](https://www.docker.com/products/docker-desktop/)에서 자신의 칩
   (Apple Silicon / Intel)에 맞는 버전을 다운로드해서 설치합니다.
2. Applications에서 Docker를 실행하고, 상단 메뉴바에 고래 아이콘이 뜨는지 확인합니다.

### Linux

배포판 공식 문서를 따라 **Docker Engine**과 **Compose plugin**을 함께 설치하세요
(예: [Ubuntu 설치 가이드](https://docs.docker.com/engine/install/ubuntu/)). Docker
Desktop 대신 CLI만 설치하는 경우가 많으므로, `sudo apt install docker-compose-plugin`처럼
compose plugin이 같이 설치됐는지 꼭 확인하세요.

## 2. 설치 확인

터미널(Windows는 PowerShell 또는 Git Bash)에서 아래 명령어를 순서대로 실행하세요.

```bash
docker --version
docker compose version
docker run hello-world
```

`hello-world`를 실행했을 때 "Hello from Docker!"로 시작하는 메시지가 나오면 정상입니다.
에러가 난다면:

- **`permission denied`** (Linux): 현재 사용자를 `docker` 그룹에 추가하고
  (`sudo usermod -aG docker $USER`) 로그아웃 후 다시 로그인하세요.
- **`Cannot connect to the Docker daemon`**: Docker Desktop이 켜져 있는지, 트레이 아이콘이
  실행 중 상태인지 확인하세요.
- **Windows에서 WSL 관련 에러**: `wsl --update`로 WSL을 최신 버전으로 올린 뒤 Docker
  Desktop을 재시작하세요.

## 3. 다음 단계

준비가 끝났다면 [Level 1 - 기본](level1/README.md)으로 이동하세요.
