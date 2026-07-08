# 인턴 교육 미션

인턴 온보딩용 실습 미션 저장소. `mission/` 아래에 미션마다 독립 폴더를 가짐.

## 미션 목록

| 미션 | 주제 |
|---|---|
| [Docker](mission/docker/README.md) | Docker / Compose 트러블슈팅 (Level 1~2) |
| [Git](mission/git/README.md) | 브랜치 병합, 충돌 해결, 히스토리 되돌리기 (Level 1) |

## 규칙

- AI 도구(ChatGPT, Claude Code 등) 사용 가능. 다만 리뷰 때 원인과 수정 이유를 본인
  말로 설명하지 못하면 통과로 인정하지 않습니다.
- 정답지는 `answer/<미션>/<레벨>.md` 형태로 모아둠. `.gitignore`의 `/answer/`로
  등록돼 있어 커밋되지 않음.

## 새 미션 추가

1. `mission/<미션 이름>/`에 폴더 생성 (예: `mission/aws/`).
2. `README.md`(미션 소개) + 레벨별 폴더(`level1/`, `level2/`, ...) 작성.
3. 정답지는 `answer/<미션 이름>/<레벨>.md`로 작성 (`answer/` 전체가 gitignore 처리됨).
4. 채점을 자동화하려면 미션 폴더 안에 `check.sh` / `check.ps1` 추가.
5. 위 표에 한 줄 추가.
6. 문서 사이트(MkDocs)에도 반영하려면 [CONTRIBUTING.md](CONTRIBUTING.md) 참고.

## 문서 사이트

미션 README들은 [MkDocs](https://www.mkdocs.org/)로도 빌드됨. 로컬 미리보기, 배포,
`mkdocs.yml` 설정 설명은 [CONTRIBUTING.md](CONTRIBUTING.md) 참고.

## 구조

```
intern-missions/
├── README.md
├── CONTRIBUTING.md              (문서 사이트 관리 가이드)
├── mkdocs.yml / requirements-docs.txt
├── .gitignore
├── mission/                     (docs_dir — 인턴이 보는 미션 콘텐츠)
│   ├── README.md
│   ├── docker/
│   │   ├── README.md / SETUP.md / check.sh / check.ps1
│   │   ├── level1/
│   │   └── level2/
│   └── git/
│       ├── README.md / SETUP.md / check.sh
│       └── level1/
└── answer/                      (트레이너 전용 정답지, 커밋 안 됨)
    ├── docker/
    │   ├── level1.md
    │   └── level2.md
    └── git/
        └── level1.md
```
