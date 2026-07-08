# 문서 사이트 관리 가이드 (MkDocs)

이 저장소의 미션 README들은 [MkDocs](https://www.mkdocs.org/) +
[Material for MkDocs](https://squidfunk.github.io/mkdocs-material/) 테마로 정적
사이트로도 빌드됨. 미션 내용을 만들거나 사이트 설정을 건드릴 사람을 위한 가이드.
인턴이 미션을 풀 때는 이 문서를 볼 필요 없음 (그건 각 미션의 `SETUP.md`).

## 1. 환경 설정

Python 3.9 이상 필요. 저장소 루트에서:

```bash
# 가상환경 생성 (한 번만)
python -m venv .venv

# 가상환경 활성화
source .venv/bin/activate       # macOS / Linux / Git Bash
.venv\Scripts\Activate.ps1      # Windows PowerShell

# 문서 빌드 의존성 설치
pip install -r requirements-docs.txt
```

`requirements-docs.txt`에는 `mkdocs`와 `mkdocs-material`만 있음. 인턴이 미션을 푸는 데
필요한 Docker/Git 등은 여기 포함되지 않음 (그건 각 미션 폴더의 `SETUP.md` 담당).

## 2. 로컬에서 미리보기

```bash
mkdocs serve
```

기본적으로 `http://127.0.0.1:8000`에서 뜨고, 마크다운 파일을 저장할 때마다 자동
새로고침됨. 정적 빌드만 필요하면:

```bash
mkdocs build       # ./site/ 에 정적 파일 생성 (git에는 커밋 안 함, .gitignore 처리됨)
mkdocs gh-deploy   # GitHub Pages로 바로 배포 (원격 저장소가 있을 때만)
```

> **Windows 참고**: 일부 Windows 환경(Application Control / Smart App Control
> 정책)에서는 `pip install --user`로 설치된 `mkdocs.exe` 실행이 차단될 수 있음.
> 이 경우 `mkdocs` 대신 `python -m mkdocs`로 실행 (예: `python -m mkdocs serve`).

## 3. `mkdocs.yml` 구조

루트의 `mkdocs.yml` 하나가 저장소 전체 문서 사이트를 정의함. 미션마다 별도 설정
파일을 두지 않음 — 새 미션이 늘어나도 이 파일의 `nav`만 고치면 됨.

```yaml
site_name: 🚀 인턴 교육 미션          # 브라우저 탭 / 헤더에 뜨는 이름
site_description: ...                  # 메타 태그용 설명

docs_dir: mission                      # 문서 소스 루트. 저장소 루트가 아니라
                                        # mission/ 폴더를 가리킴 — answer/ 등
                                        # 미션 콘텐츠가 아닌 것들은 애초에 안 보임.

theme:
  name: material
  language: ko
  palette: [...]                       # 라이트/다크 모드 토글
  features:
    - navigation.top       # 상단 네비게이션 바
    - navigation.instant   # 페이지 전환 시 새로고침 없이 즉시 전환
    - navigation.tracking  # URL 해시가 스크롤 위치를 따라감
    - content.code.copy    # 코드 블록에 복사 버튼
    - search.suggest       # 검색어 자동완성

nav:                                   # 왼쪽 사이드바에 보일 목차 (직접 순서 지정)
  - 소개: README.md
  - Docker:
      - 소개: docker/README.md
      - 환경설정: docker/SETUP.md
      - Level 1: docker/level1/README.md
      - Level 2: docker/level2/README.md
  - Git:
      - 소개: git/README.md
      - 환경설정: git/SETUP.md
      - Level 1: git/level1/README.md

exclude_docs: |                        # docs_dir(mission/) 안에 있지만
                                        # 사이트에는 안 보일 것들
  check.sh           # 셀프 체크 스크립트
  check.ps1
  docker/level1/app/         # 미션 소스 코드 (README에서 참조는 하되 사이트 페이지는 아님)
  docker/level2/app/
  docker/level1/compose.yml
  docker/level2/compose.yml
  docker/level2/.env.example
  docker/level2/.gitignore
  git/level1/.gitignore
  git/level1/workspace/
```

`navigation.sections`는 일부러 안 켬 — 켜면 사이드바가 항상 펼쳐진 섹션으로
그룹핑돼서 스크린샷 같은 "접혔다 펼쳐지는 트리 + 활성 항목 강조선" 느낌이 안 남.
기본값(트리 아코디언)을 그대로 쓰는 게 가시성이 더 좋음.

핵심은 세 가지:

- **`docs_dir`은 저장소 루트가 아니라 `mission/` 폴더를 가리킴.** `answer/`,
  `CONTRIBUTING.md`, `mkdocs.yml` 자체처럼 인턴이 볼 필요 없는 것들은 `docs_dir`
  바깥에 있어서 애초에 사이트 대상이 아님 — `exclude_docs`로 일일이 뺄 필요가 없음.
- **미션이 늘어나면 `nav`에 최상위 섹션만 추가하면 됨.** `docs_dir`을 다시 옮길
  필요 없이 `mission/<새 미션>/...` 경로를 nav에 추가하기만 하면 됨.
- **README를 사이트용으로 따로 복사하지 않음.** GitHub에서 보는 README와 MkDocs
  사이트가 같은 파일을 참조하므로, 미션 문서를 고치면 사이트에도 바로 반영됨.
  대신 `app/`, `compose.yml`, 체크 스크립트, 연습용 저장소(`workspace/`)처럼
  "사람이 읽는 문서가 아닌" 파일은 `exclude_docs`로 제외해야 함.

## 4. 새 미션을 추가할 때 (문서 사이트 관련 체크리스트)

`README.md`의 "새 미션 추가" 절차(폴더/README/정답지/check 스크립트)를 마친 뒤,
사이트에 반영하려면:

1. `nav`에 새 최상위 섹션 추가 (`소개` / `환경설정` / 레벨별 페이지).
2. 정답지, 스크립트, 앱 소스, 연습용 저장소처럼 사이트에 노출되면 안 되는 경로를
   `exclude_docs`에 추가. (정답지는 애초에 `mission/` 바깥의 `answer/`에 두므로
   보통 여기엔 해당 안 됨.)
3. `mkdocs serve`로 로컬에서 사이드바와 링크가 의도대로 뜨는지 확인 후 커밋.
