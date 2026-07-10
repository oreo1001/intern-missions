# 인턴 교육 미션

인턴 온보딩용 실습 미션 저장소. `mission/` 아래에 미션마다 독립 폴더를 가짐.

## 미션 목록

| 미션 | 주제 |
|---|---|
| [Docker](mission/docker/README.md) | Docker / Compose 트러블슈팅 (Level 1~2) |
| [Linux](mission/linux/README.md) | 리눅스 서버 명령어: 파일/권한, 장애 진단, SSH/전송 (Level 1~3) |
| [Git](mission/git/README.md) | 브랜치, 태그/fork, 병합과 되돌리기 (Level 1~3) |

## 규칙

- AI 도구(ChatGPT, Claude Code 등) 사용 가능. 다만 리뷰 때 원인과 수정 이유를 본인
  말로 설명하지 못하면 통과로 인정하지 않습니다.
- 정답지는 `answer/<미션>/<레벨>.md` 형태로 모아둠. `answer/`는 [transcrypt](CONTRIBUTING.md#5-answer-폴더-암호화-transcrypt)로
  암호화되어 커밋되며, 비밀번호를 아는 사람의 로컬에서만 평문으로 보임.

## 새 미션 추가

1. `mission/<미션 이름>/`에 폴더 생성 (예: `mission/aws/`).
2. `README.md`(미션 소개) + 레벨별 폴더(`level1/`, `level2/`, ...) 작성.
3. 정답지는 `answer/<미션 이름>/<레벨>.md`로 작성 (`answer/`는 transcrypt로 자동 암호화됨).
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
│   ├── linux/
│   │   ├── README.md / SETUP.md / check.sh / check.ps1
│   │   ├── level1/
│   │   ├── level2/
│   │   └── level3/
│   └── git/
│       ├── README.md / SETUP.md / check.sh
│       ├── level1/
│       ├── level2/
│       └── level3/
└── answer/                      (트레이너 전용 정답지, transcrypt로 암호화되어 커밋)
    ├── docker/
    │   ├── level1.md
    │   └── level2.md
    ├── linux/
    │   ├── level1.md
    │   ├── level2.md
    │   └── level3.md
    └── git/
        ├── level1.md
        ├── level2.md
        └── level3.md
```
