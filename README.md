# Unity-Codex-TemplateMD
Unity + Codex development rules and CLI integration templates

## Windows Codex 기본 설정 설치

- [CodexDefaultConfig.bat](Batch/CodexDefaultConfig.bat): 저장소의 `.codex/config.toml`을 사용자 기본 설정으로 적용합니다. 기존 설정이 있으면 확인 후 백업합니다.
- [설치 방법 및 주의사항](Batch/CodexDefaultConfig_README.md): 실행 방법, 설정 우선순위, PC별 경로 관련 주의사항.

## Windows Codex CLI Stable 업데이트 (선택 메뉴)

- [CodexCLIUpdate.bat](Batch/CodexCLIUpdate.bat) + [CodexCLIUpdate.ps1](Batch/CodexCLIUpdate.ps1): 더블클릭 시 **1. 버전 확인 / 2. 업데이트 / 3. 종료** 메뉴가 표시됩니다. 실제 업데이트는 기존 안전 검사 후 사용자 `Y/yes` 동의가 있어야 실행됩니다.
- [CodexCLIUpdate 사용 설명서](Batch/CodexCLIUpdate_README.md): 명령줄의 `-Action Check` 및 `-Action Update`는 메뉴 없이 기존 방식으로 동작하며 종료 코드를 유지합니다.

## Codex PowerShell Sandbox 진단

- [CodexSandboxTest.bat](Batch/CodexSandboxTest.bat) + [CodexSandboxTest.ps1](Batch/CodexSandboxTest.ps1): Codex 셸에서 Workspace 파일 생성·읽기·삭제와 오류 보고를 검사하는 도구입니다.
- [CodexSandboxTest 사용법](Batch/CodexSandboxTest_README.md): Codex 내부 실행과 탐색기 실행의 차이, 권한 제한, 실패 처리 안내.

## Unity CLI Stable 업데이트

- [UnityCLIUpdate.bat](Batch/UnityCLIUpdate.bat) + [UnityCLIUpdate.ps1](Batch/UnityCLIUpdate.ps1): Windows에서 Unity CLI Stable 버전을 확인하고, 명시적으로 승인하면 CLI만 업데이트합니다.
- [UnityCLIUpdate 사용 설명서](Batch/UnityCLIUpdate_README.md): `-Action Check`(기본/읽기 전용), `-Action Update`(Y 승인 필요), 오류 및 적용 대기 상태.

## Codex CLI 명령어 가이드

- [Codex CLI 명령어 가이드 (HTML)](Codex_CLI_명령어_가이드.html): **Codex CLI 0.177.0 기준(0.176.0 포함)**. 기존 0.175.0 Cloud/Apply 명령 폐기 및 `-c` 설정 제한을 보존하면서, 승인 기본값, `codex exec --json` 이벤트, Cloud `/plugins`, 관리형 OpenTelemetry 및 Hook·Sandbox 개선을 추가했습니다. 검색·복사 및 Unity/Windows 예제 제공 (2026-12-11 검토).
- [Codex CLI 운영 규칙](MD/CODEX_TOOLING.md): **승인·설정·Sandbox·Cloud·JSONL·Plugin·Hook·관측**을 기능별로 관리하고 9절 호환성 표에는 최소 변경 버전만 기록합니다. 기존 `.codex/config.toml`의 `approvals_reviewer = "auto_review"` 및 업데이트 BAT/PS1은 변경하지 않았습니다.

## Unity CLI · MCP · Pipeline 관리

- [Unity 도구 규칙](MD/UNITY_TOOLING.md): 1.3.0의 Skill 이름 변경과 `unity skill list --format json` 상태 정보, Cloud Build 사전 검증, Unity 7 JSON 응답 구조, CI 및 네트워크 오류 처리.
- [UnityCodexSetup 실행 및 진단](Batch/UnityCodexSetup_README.md): 설치된 CLI가 1.3.0 이상이면 Skill별 `version`/`modified`/`current`/`behind`를 읽기 전용으로 점검합니다. 기존 사용자 편집 Skill을 자동 삭제하거나 다시 설치하지 않습니다.

## Unity CLI 명령어 가이드

- [Unity CLI 1.3.0 명령어 가이드 (HTML)](Unity_CLI_명령어_가이드.html): 자주 사용하는 명령, 공개 최상위 명령, 공식 문서 기반 실행 예제 840개, Skill·MCP·Pipeline·Cloud Build·VCS·CI, 공통 옵션·종료 코드 및 Windows 실전 활용을 정리했습니다.
- HTML 내부에서 검색·복사가 가능하며, `unity commands --format json` 내보내기 결과를 로컬에서 불러와 사용 중인 CLI·Plugin·Editor의 명령을 확인할 수 있습니다. (Unity CLI 1.3.0, 2026-12-04 검토)
