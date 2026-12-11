# 개발 도구·설치·업데이트·진단 자료 목록

여기는 **기존 `Batch/` 파일을 목적별로 찾아가는 색인**이다. 스크립트를 새로 설치하거나 실행하지 않으며, 상세 인수·종료 코드·보안 제한은 각 스크립트의 README를 기준으로 한다.

## 1. 빠른 도구 목록

| 목적 | 기존 실행 파일 | 안내서 | 주의 |
|---|---|---|---|
| Codex 기본 설정 적용 | [CodexDefaultConfig.bat](../Batch/CodexDefaultConfig.bat) | [사용법](../Batch/CodexDefaultConfig_README.md) | 사용자 `config.toml`을 **승인 후 백업·교체할 수 있음** |
| Codex CLI Stable 조회·업데이트 | [CodexCLIUpdate.bat](../Batch/CodexCLIUpdate.bat) · [PS1](../Batch/CodexCLIUpdate.ps1) | [사용법](../Batch/CodexCLIUpdate_README.md) | Check와 Update를 구분; 실행 중 Codex 갱신 금지 |
| Codex PowerShell Sandbox 진단 | [CodexSandboxTest.bat](../Batch/CodexSandboxTest.bat) · [PS1](../Batch/CodexSandboxTest.ps1) | [사용법](../Batch/CodexSandboxTest_README.md) | 지정 Workspace에서 테스트 파일 생성·삭제 |
| Unity CLI Stable 조회·업데이트 | [UnityCLIUpdate.bat](../Batch/UnityCLIUpdate.bat) · [PS1](../Batch/UnityCLIUpdate.ps1) | [사용법](../Batch/UnityCLIUpdate_README.md) | Check와 사용자 승인 Update 분리 |
| Unity + Codex 환경 점검·선택 설치 | [UnityCodexSetup.bat](../Batch/UnityCodexSetup.bat) · [PS1](../Batch/UnityCodexSetup.ps1) | [사용법](../Batch/UnityCodexSetup_README.md) | 옵션에 따라 Unity CLI·Plugin·MCP·Pipeline이 변경될 수 있음 |
| Unity CLI 인증 만료 진단·복구 | [UnityAuthRepair.bat](../Batch/UnityAuthRepair.bat) · [PS1](../Batch/UnityAuthRepair.ps1) | [사용법](../Batch/UnityAuthRepair_README.md) | Check는 조회; Repair·로그인은 사용자 선택 |
| Git 작업 지원 | [GitWorkflow.bat](../Batch/GitWorkflow.bat) · [PS1](../Batch/GitWorkflow.ps1) · [PullCommitPush.bat](../Batch/PullCommitPush.bat) | [Git 안전 규칙](../MD/GIT.md) | 기존 변경·원격·브랜치·대용량 파일을 확인한 뒤 사용 |

`Batch/`의 BAT/PS1은 서로 의존할 수 있다. 같은 기능의 BAT와 PS1을 **이름만 보고 서로 다른 폴더로 분리하지 않는다**.

## 2. 명령어 참고서

| 참고 자료 | 실제 범위 |
|---|---|
| [Codex CLI 명령어 HTML](../Codex_CLI_명령어_가이드.html) | 공개 명령, 하위 명령, 설정·Cloud, TUI 슬래시 명령, 버전별 변경 이력, 검색·복사 |
| [Unity CLI 명령어 HTML](../Unity_CLI_명령어_가이드.html) | Unity CLI·Skill·MCP·Pipeline·Cloud Build·CI·종료 코드 및 검색·복사 |
| [Codex 도구 운영 규칙](../MD/CODEX_TOOLING.md) | 실제 적용되는 승인·설정·JSONL·Plugin·Hook·Sandbox |
| [Unity 도구 운영 규칙](../MD/UNITY_TOOLING.md) | Unity CLI·MCP·Pipeline·Editor 점검·승인·오류 판정 |

HTML은 작성 시점 기준의 참고서다. 실제 실행 옵션은 설치된 CLI의 `--help`, 공식 문서 및 조직 정책을 우선 확인한다.

## 3. 설치·확인 구분

- **읽기 전용 확인:** 가능한 경우 도구별 `-Action Check`, `--version`, `--help`로 상태를 확인한다. CLI의 네트워크 조회와 인증 상태에 따라 실제 결과가 달라질 수 있다.
- **명시적 설치·업데이트:** `-Action Update`, `Setup`, `Repair` 등은 파일·CLI·인증·Plugin·패키지 상태를 바꿀 수 있다. 해당 README의 영향 범위를 확인하고 승인받는다.
- **진단용 임시 쓰기:** Sandbox 진단처럼 실제 임시 파일을 만드는 도구는 단순 조회와 구분한다.
- **Git 지원 도구:** 커밋·푸시·원격 변경은 일반 CLI 점검에 포함하지 않는다. 사용자 요청·저장소 안전 규칙을 확인한다.

## 4. 공식 안정 릴리스와 문서

| 대상 | 공식 자료 | 분리해야 할 것 |
|---|---|---|
| Codex CLI | [openai/codex Releases](https://github.com/openai/codex/releases/latest) | Codex 앱·VS Code 확장 버전, Cloud 기능 |
| Unity CLI | [Unity CLI 릴리스 노트](https://docs.unity.com/en-us/unity-cli/release-notes) | Unity Hub·Editor, Unity Package 및 Skill |
| Unity Agent / Skill | [Unity 공식 Agent Plugin 안내](https://docs.unity.com/en-us/ai/unity-plugin/codex) | Codex Plugin·Unity Skill·MCP 등록은 개별 검증 |
| Git | [Git 공식 사이트](https://git-scm.com/) | 저장소 내용·Stage·Commit·Push 조건 |

도구의 **최신** 여부는 온라인 조회 시각과 공식 Stable 후보를 함께 기록한다. 네트워크 오류 또는 미확인 상태를 최신으로 보고하지 않는다.

## 5. 새 도구가 추가될 때

1. **이 파일의 해당 행**에 목적·파일·안내서·설치/쓰기 영향만 등록한다.
2. 실행 방법·옵션·종료 코드·승인 정책은 개별 도구의 README 또는 기존 담당 규칙 문서에 유지한다. 이 색인에 스크립트 내용을 중복 복사하지 않는다.
3. 스크립트가 없는데 있다고 적지 않는다. 실제 지원 명령을 확인하고 최소 권한으로 진단한다.
4. 파일 이동이 필요하면 BAT/PS1의 상대경로와 문서 링크, 사용 중인 프로젝트의 호출 경로를 함께 검증한다.
