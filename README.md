# 인턴 교육 미션

인턴 온보딩용 실습 미션 저장소. 미션마다 독립 폴더 + 자체 README.

## 미션 목록

| 미션 | 주제 |
|---|---|
| [docker-mission](docker-mission/README.md) | Docker / Compose 트러블슈팅 (Level 1~2, 총 7버그) |

## 규칙

- AI 도구(ChatGPT, Claude Code 등) 사용 가능. 단, 리뷰 때 원인과 수정 이유를 본인 말로 설명하지 못하면 통과로 안 침.
- `ANSWER-KEY.md`는 트레이너 전용 문서. `.gitignore`에 이미 등록돼 있어 커밋되지 않음.

## 새 미션 추가

1. 루트에 폴더 생성 (예: `git-mission/`).
2. `README.md` + `ANSWER-KEY.md` 작성 (`ANSWER-KEY.md`라는 이름을 쓰면 gitignore가 자동 적용됨).
3. 채점을 자동화하려면 그 폴더 안에 `check.sh` / `check.ps1` 추가.
4. 위 표에 한 줄 추가.

## 구조

```
intern-missions/
├── README.md
├── .gitignore
└── docker-mission/
```
