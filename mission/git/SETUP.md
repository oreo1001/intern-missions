# 환경설정

이 미션은 로컬에 Git만 설치되어 있으면 됩니다.

## 1. Git 설치 확인

```bash
git --version
```

버전이 안 뜬다면 [git-scm.com](https://git-scm.com/downloads)에서 설치하세요.

## 2. 사용자 정보 확인

커밋을 만들려면 이름/이메일이 설정돼 있어야 합니다.

```bash
git config --global user.name
git config --global user.email
```

둘 다 비어 있다면 설정하세요.

```bash
git config --global user.name "Your Name"
git config --global user.email "you@example.com"
```

## 3. 다음 단계

준비가 끝났다면 [Level 1](level1/README.md)로 이동하세요.
