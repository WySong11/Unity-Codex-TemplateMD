# Unity-Codex-TemplateMD

**Unity · Codex 개발 환경 설정, 도구 관리, 기술 자료, 재사용 가능한 게임 개발 규칙**을 함께 제공하는 저장소입니다.

이 저장소의 기존 **`AGENTS.md`와 `MD/` 규칙 문서 11개는 위치와 내용을 유지**합니다. Unity 프로젝트에 가져다 쓰는 규칙 템플릿과, Windows 개발 환경을 준비·관리하는 기술 자료를 서로 구분합니다.

## 바로 시작하기

| 목적 | 안내 문서 |
|---|---|
| 처음 방문 / 자료 탐색 | **[시작 가이드](Docs/START_HERE.md)** |
| Windows 11 · Git · Codex · Unity 환경 확인 | [개발 환경 설정](Docs/ENVIRONMENT_SETUP.md) |
| 설치·업데이트·진단 스크립트 목록 | [도구 및 스크립트 색인](Docs/TOOLS_CATALOG.md) |
| 기존 AGENTS.md 및 MD 규칙 프로젝트에 가져오기 | [Unity 템플릿 사용법](Docs/TEMPLATE_USAGE.md) |
| 명령어·문서·도구의 최신 상태 관리 | [자료실 유지보수](Docs/MAINTENANCE.md) |

## 주요 자료

| 자료 | 바로가기 | 내용 |
|---|---|---|
| Codex 기본 설정 | [`.codex/config.toml`](.codex/config.toml) | 기존 설정 원본. PC 전용 경로·Plugin·승인 설정이 포함될 수 있으므로 적용 전 검토 |
| Codex CLI 명령어 가이드 | **[Codex CLI HTML](Codex_CLI_명령어_가이드.html)** | 명령어·TUI·Cloud·설정·버전별 변경, 검색·복사. **0.177.3 Stable(2026-12-12 검토)**: GPT-6.3 Astra가 번들 카탈로그의 기본 모델로 추가되고 Amazon Bedrock·Google Vertex AI 지원 및 제공업체별 추론·속도 옵션 필터링을 개선했습니다. 0.177.1 오디오·버퍼링·Linux musl 패치 이력도 유지합니다. 기존 명시적 모델 설정은 변경하지 않았습니다. |
| Unity CLI 명령어 가이드 | **[Unity CLI HTML](Unity_CLI_명령어_가이드.html)** | Unity CLI·Skill·MCP·Pipeline·Cloud Build·종료 코드, 검색·복사 (1.3.0 검토 기준) |
| 프로젝트 규칙 | [AGENTS.md](AGENTS.md) · [MD/READ.md](MD/READ.md) | 기존 `AGENTS.md`와 `MD/`의 규칙 11개를 원본 경로로 제공 |
| Codex 운영 규칙 | [MD/CODEX_TOOLING.md](MD/CODEX_TOOLING.md) | Codex CLI 승인·설정·Sandbox·JSONL·Plugin·Hook·관측·모델/제공업체 기능 제약 |
| Unity 운영 규칙 | [MD/UNITY_TOOLING.md](MD/UNITY_TOOLING.md) | Unity CLI·MCP·Pipeline·Editor 연결·검증 |
| 템플릿 상세 HTML | [파일별 사용 가이드](TemplateMD_파일별_사용_가이드.html) · [웹용 시작 페이지](index.html) | 프로젝트용 규칙을 복사·적용하는 기존 안내 |

## 설치·업데이트·진단 도구

| 용도 | 실행 파일 | 자세한 사용법 |
|---|---|---|
| Codex 사용자 기본 설정 적용 | [CodexDefaultConfig.bat](Batch/CodexDefaultConfig.bat) | [설정 백업·교체 안내](Batch/CodexDefaultConfig_README.md) |
| Codex CLI Stable 조회·업데이트 | [CodexCLIUpdate.bat](Batch/CodexCLIUpdate.bat) · [PS1](Batch/CodexCLIUpdate.ps1) | [Check / Update 메뉴·승인](Batch/CodexCLIUpdate_README.md) |
| Unity CLI Stable 조회·업데이트 | [UnityCLIUpdate.bat](Batch/UnityCLIUpdate.bat) · [PS1](Batch/UnityCLIUpdate.ps1) | [Check / Update 메뉴·승인](Batch/UnityCLIUpdate_README.md) |
| Unity·Codex 개발 환경 점검 | [UnityCodexSetup.bat](Batch/UnityCodexSetup.bat) · [PS1](Batch/UnityCodexSetup.ps1) | [Plugin·MCP·Skill·Pipeline 안내](Batch/UnityCodexSetup_README.md) |
| Codex Sandbox PowerShell 진단 | [CodexSandboxTest.bat](Batch/CodexSandboxTest.bat) · [PS1](Batch/CodexSandboxTest.ps1) | [테스트 파일 쓰기·삭제 주의](Batch/CodexSandboxTest_README.md) |
| Unity CLI 인증 만료 진단·복구 | [UnityAuthRepair.bat](Batch/UnityAuthRepair.bat) · [PS1](Batch/UnityAuthRepair.ps1) | [Check / Repair·로그인 안내](Batch/UnityAuthRepair_README.md) |
| Git 작업 도구 | [GitWorkflow.bat](Batch/GitWorkflow.bat) · [PS1](Batch/GitWorkflow.ps1) | [Git 작업 안전 규칙](MD/GIT.md) |

실행 파일은 **목적에 맞는 항목만 선택**하세요. `-Action Check` 또는 `--version`과 실제 설치·업데이트·인증 변경 명령은 다릅니다. Sandbox 진단 도구는 대상 Workspace에 테스트 파일을 생성·삭제할 수 있습니다.

## 재사용할 기존 Unity 개발 템플릿

```text
UnityProject/
├── AGENTS.md
└── MD/
    ├── READ.md
    ├── PROJECT_RULES.md
    ├── FILE.md
    ├── HISTORY.md
    ├── GIT.md
    ├── BUILD.md
    ├── CODEX_TOOLING.md
    ├── UNITY_TOOLING.md
    ├── UNITY_CS_CODING_RULES.md
    ├── UNITY_ASSEMBLY_RULES.md
    └── UNITY_ASSET_RULES.md
```

기존 프로젝트에 같은 파일이 있다면 무조건 덮어쓰지 말고 [템플릿 사용법](Docs/TEMPLATE_USAGE.md)에 따라 비교·병합하세요. `PROJECT_RULES.md`의 프로젝트 고유 결정은 실제 Unity 버전·패키지·구현을 확인해 관리합니다.

## 관리 원칙

- **기존 유지:** 루트 `AGENTS.md`, `MD/` 규칙 11개, `.codex/config.toml`, `Batch/` 실행 파일, 기존 HTML 가이드의 내용·경로.
- **신규 추가:** `Docs/`의 시작·환경 설정·도구 색인·템플릿 적용·유지보수 안내 5개.
- 명령어·옵션은 설치된 버전의 `--help`와 공식 릴리스를 확인합니다. **문서 읽기·저장소 복제만으로 도구 설치·업데이트가 실행되지 않습니다.**
- 별도 Harness 저장소는 실제 검증·Hook 및 품질 게이트를 담당하며, 이 저장소는 환경 설정과 자료·규칙 템플릿을 관리합니다.

공식 참고: [Codex CLI 릴리스](https://github.com/openai/codex/releases/latest) · [Unity CLI 릴리스](https://docs.unity.com/en-us/unity-cli/release-notes).
