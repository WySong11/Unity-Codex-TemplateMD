# 자료실 유지보수 및 업데이트 기준

이 문서는 **개발 환경 설정·도구 관리·기술 자료 저장소**를 관리하기 위한 안내다. Unity 프로젝트에 복사해서 쓰는 루트 `AGENTS.md`, `MD/` 11개 규칙은 **요청 없이 재구성·이동·갱신하지 않는다**. 실제 실행 정책은 해당 규칙 문서가 담당한다.

## 1. 자료 유형별 유지보수 책임

| 자료 유형 | 현재 파일 위치 | 업데이트 방식 |
|---|---|---|
| 개발 환경 안내 | [ENVIRONMENT_SETUP.md](ENVIRONMENT_SETUP.md) | 설치·확인 절차가 실제 변경될 때 수정 |
| 도구 색인 | [TOOLS_CATALOG.md](TOOLS_CATALOG.md) | 기존 Batch 실행기·안내서가 추가/변경될 때 행 갱신 |
| 명령어 상세·릴리스 이력 | [Codex CLI HTML](../Codex_CLI_명령어_가이드.html), [Unity CLI HTML](../Unity_CLI_명령어_가이드.html) | 공식 릴리스 및 실제 명령 검증 후 수정 |
| 템플릿 적용 설명 | [TEMPLATE_USAGE.md](TEMPLATE_USAGE.md) | 프로젝트 적용·파일 복사 방법이 달라질 때만 수정 |
| 프로젝트 규칙 원본 | [AGENTS.md](../AGENTS.md) 및 [MD/](../MD/READ.md) | **별도로 규칙 변경 요청을 받은 경우에만** 수정 |
| 도구 실행 스크립트 | [Batch/ 색인](TOOLS_CATALOG.md) | 실행 호환성·안전 문제 또는 기능 변경이 있을 때 수정 |
| 자료실 시작점 | [README.md](../README.md), [START_HERE.md](START_HERE.md) | 자료 위치·역할·탐색 경로가 달라질 때만 수정 |

## 2. 새 버전 확인과 업데이트 분류

1. 실제 도구가 출력하는 설치 버전·실행 경로와 공식 Stable 릴리스를 비교한다. 사전 설치된 Preview·Cloud 버전과 CLI Stable을 혼동하지 않는다.
2. 변경을 **기능/호환성 변화**, **폐기 명령·설정 변경**, **단순 버그 수정·UI 개선**으로 분류한다.
3. 실제 명령 동작에 영향을 준다면 해당 CLI HTML 및 필요할 경우 담당 **기능별 규칙 문서**의 관련 절만 수정한다. 새 버전마다 새 절을 무조건 추가하지 않는다.
4. 단순 변경이 운영 규칙과 무관하면 릴리스 상세 자료만 갱신한다. 최신 버전을 확인하지 못하면 **확인 불가**로 기록한다.
5. Codex CLI와 Unity CLI·Editor·Plugin·Skill·MCP·Harness는 서로 다른 수명주기다. 한 도구가 업데이트됐다고 다른 도구를 자동 재설치·업데이트하지 않는다.

## 3. 변경하지 않아야 할 기본 요소

- 프로젝트 복사용 루트 `AGENTS.md` 및 `MD/` 11개 규칙의 **경로·내용·상대링크**를 이 자료실 작업 때문에 변경하지 않는다.
- [`.codex/config.toml`](../.codex/config.toml)의 사용자별 경로·승인·Sandbox·Plugin 설정을 버전 안내만을 이유로 변경하지 않는다.
- `Batch/`의 BAT/PS1은 서로 호출하는 상대경로를 확인하지 않고 이동하지 않는다.
- 문서 갱신만으로 Codex CLI 자체 업데이트, `unity setup codex`, Unity Editor 컴파일·빌드, Hook 설치, 로그인 변경, Git 자동화 실행을 시작하지 않는다.
- 비밀정보·개인 경로·토큰은 문서·콘솔 예제·Git 커밋에 추가하지 않는다.

## 4. 문서·링크 검증 체크리스트

- [ ] 새 문서의 GitHub 상대경로가 실제 존재하는 파일을 가리킨다.
- [ ] `README.md`와 [START_HERE.md](START_HERE.md)의 바로가기가 최신이다.
- [ ] BAT·PS1의 경로와 지원 인수·승인 조건을 **실제 소스/안내서**에서 확인했다.
- [ ] HTML 가이드의 기존 검색·복사 및 링크를 보존했다.
- [ ] 기존 프로젝트 규칙 11개 및 루트 `AGENTS.md`를 변경하지 않았다(별도 요청이 없다면).
- [ ] Markdown을 UTF-8 without BOM + LF 형식으로 작성하고 한국어 텍스트와 링크를 검증했다.
- [ ] 정적 문서 검토·명령 Help 확인·실제 Windows 실행·Unity Editor 테스트를 구분해 보고했다.
- [ ] Git Commit·Push는 실제 저장소 상태·사용자 지시·권한 정책을 확인해 수행했다.

## 5. 결과 보고

작업 보고에는 **변경된 파일과 변경하지 않은 주요 파일**, 공식 근거, 확인한 버전·날짜, 실제 검사 방법, 검증하지 못한 실행 환경을 명확히 구분한다. 문서 추가만 수행한 경우 설치·업데이트·연결·테스트 성공으로 표현하지 않는다.

공식 자료: [Codex CLI 릴리스](https://github.com/openai/codex/releases/latest) · [Unity CLI 릴리스](https://docs.unity.com/en-us/unity-cli/release-notes) · [Git](https://git-scm.com/).
