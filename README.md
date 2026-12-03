# Unity-Codex-TemplateMD
Unity + Codex development rules and CLI integration templates

## Windows Codex 기본 설정 설치

- [CodexDefaultConfig.bat](Batch/CodexDefaultConfig.bat): 저장소의 `.codex/config.toml`을 사용자 기본 설정으로 적용합니다. 기존 설정이 있으면 확인 후 백업합니다.
- [설치 방법 및 주의사항](Batch/CodexDefaultConfig_README.md): 실행 방법, 설정 우선순위, PC별 경로 관련 주의사항.

## Codex PowerShell Sandbox 진단

- [CodexSandboxTest.bat](Batch/CodexSandboxTest.bat) + [CodexSandboxTest.ps1](Batch/CodexSandboxTest.ps1): Codex 셸에서 Workspace 파일 생성·읽기·삭제와 오류 보고를 검사하는 도구입니다.
- [CodexSandboxTest 사용법](Batch/CodexSandboxTest_README.md): Codex 내부 실행과 탐색기 실행의 차이, 권한 제한, 실패 처리 안내.
