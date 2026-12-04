# Unity + Codex 설치 및 점검 배치 파일

이 폴더의 `UnityCodexSetup.bat`과 `UnityCodexSetup.ps1`은 기존 `GitWorkflow.bat` / `GitWorkflow.ps1`과 독립적으로 동작합니다. **Git Pull·Commit·Push를 실행하지 않습니다.** Windows PowerShell 5.1 이상을 대상으로 작성했습니다.

## 1. 추가 파일

| 파일 | 역할 |
|---|---|
| `UnityCodexSetup.bat` | 더블클릭 또는 명령줄 실행 진입점. PowerShell 스크립트 호출 |
| `UnityCodexSetup.ps1` | Unity CLI, Pipeline, Codex Plugin·Skill, MCP 상태 점검 및 선택적 설치·업데이트 |
| `UnityCodexSetup_README.md` | 적용·사용 설명서 |
| [`UnityAuthRepair.bat`](UnityAuthRepair.bat) · [`UnityAuthRepair.ps1`](UnityAuthRepair.ps1) | CLI 인증 만료 시 읽기 전용 점검·선택적 계정 전환·브라우저 로그인 복구 ([설명서](UnityAuthRepair_README.md)) |
| [`CodexCLIUpdate.bat`](CodexCLIUpdate.bat) · [`CodexCLIUpdate.ps1`](CodexCLIUpdate.ps1) | **Codex CLI Stable 확인 및 별도 유지보수 업데이트**. 기존 Codex 세션을 자동 종료·재시작하지 않음 ([설명서](CodexCLIUpdate_README.md)) |

파일은 기존 템플릿 저장소의 `Batch/` 폴더에 **같이** 추가합니다. `.bat`은 CRLF, `.ps1`과 `.md`는 LF이며 모두 UTF-8 without BOM입니다. `.bat` 및 `.ps1`의 실행 메시지는 Windows PowerShell 5.1에서 한글 인코딩 문제를 피하도록 영문으로 작성했습니다.

## 2. 사용법

저장소의 `Batch/UnityCodexSetup.bat`을 더블클릭하면 메뉴가 열립니다.

| 메뉴 | 동작 | 프로젝트 파일 변경 여부 |
|---|---|---|
| `1 Check` | 설치 여부·버전·패키지 선언·Codex·MCP 읽기 전용 점검, 1.2.0 이상에서 `preflight` 조회 | 없음 |
| `2 Setup` | 최신 stable CLI 설치·업데이트, Pipeline과 동반 Agent Skill 설치·업그레이드 | **Pipeline 및 Skill 변경은 사용자 승인 시** 가능 |
| `3 Codex` | `unity setup codex --dry-run` 확인 후 공식 Plugin·Skill 설정 | **사용자 승인 시** 가능 (사용자/에이전트 설정) |
| `4 Mcp` | `unity mcp configure codex --dry-run` 확인 후 설정 | **사용자 승인 시** 가능 (Codex 설정) |
| `5 All` | 최신 stable CLI 준비 후 Pipeline·동반 Skill → Codex → MCP 단계 실행 | **Pipeline·Skill·Codex·MCP 변경은 단계별 사용자 승인 시** 가능 |

명령줄에서 바로 실행하려면 PowerShell 또는 CMD에서:

```bat
Batch\UnityCodexSetup.bat -Action Check
Batch\UnityCodexSetup.bat -Action Setup -ProjectPath "D:\Dev\MyUnityProject"
Batch\UnityCodexSetup.bat -Action Codex
Batch\UnityCodexSetup.bat -Action Mcp
Batch\UnityCodexSetup.bat -Action All -ProjectPath "D:\Dev\MyUnityProject"
```

`-ProjectPath` 생략 시 현재 디렉터리 또는 Batch 폴더의 부모 디렉터리에서 Unity 프로젝트인지 검사합니다. 프로젝트 루트가 확인되지 않으면 Pipeline 단계는 건너뛰고, 메뉴에서 경로 입력을 제안합니다. 실제 Unity 프로젝트는 `Assets/`, `Packages/manifest.json`, `ProjectSettings/ProjectVersion.txt`가 존재해야 합니다. 템플릿 문서 저장소 자체는 Unity 프로젝트가 아니므로 **Pipeline 패키지를 템플릿 저장소에 설치하지 않습니다.**

## 3. 점검 및 설치 범위

**Unity CLI 신규 설치:** `Setup`과 `All`은 Unity 공식 배포 목록에서 최신 **stable**을 확인합니다. 사용자가 승인하면 공식 Windows 설치 스크립트를 다운로드하고 SHA-256을 표시한 뒤, 실행 승인 후 조회한 정식 릴리스를 설치합니다. CLI 설치 중에는 공식 설치 스크립트의 자동 Skill 설정을 건너뜁니다. 필요하면 `-CliChannel stable`을 명시할 수 있습니다.

**기존 CLI 갱신:** `Setup`과 `All`을 선택하면 현재 버전·채널을 확인하고, 최신 stable 후보를 검증한 뒤 `unity self-update --channel stable --yes --format json`을 실행합니다. 프리릴리스 설치본도 같은 절차로 stable로 전환하며, 이후에는 최신 stable을 따릅니다. 업데이트 결과가 `appliesAfterExit`이고 새 버전이 아직 보이지 않으면 **적용 대기**로 표시합니다. 새 터미널에서 `-Action Check`로 확인한 후 중단된 단계를 다시 실행하세요.

**Pipeline:** 실제 Unity 6 이상 프로젝트에서 `com.unity.pipeline`을 `Packages/manifest.json` 및 `packages-lock.json`으로 확인합니다. 미설치인 경우 `unity pipeline install --project-path <프로젝트>`를 실행하고, 이미 설치된 경우 버전 목록 조회 및 승인 후 `unity pipeline upgrade --project-path <프로젝트>`를 실행할 수 있습니다. 자동 최신화 정책을 위해 공식 CLI가 버전을 선택하게 하되, 비호환·버전 고정·비레지스트리 패키지 출처는 보존해야 합니다. `.meta`, 씬, 프리팹을 직접 편집하지 않습니다. **버전 조회 성공만으로 최신·호환성을 단정하지 않습니다.**

**CLI 1.1.0의 Pipeline 동반 Skill 설치:** `unity pipeline install`·`upgrade`는 프로젝트의 `com.unity.pipeline` 패키지와 공식 `unity-pipeline` Agent Skill을 함께 설치·업데이트할 수 있습니다. 대상은 실행 중인 Agent 및 기존 Unity Skill이 설치된 클라이언트입니다. 사용자 정의 `AGENTS.md`·`MD/` 문서의 수정과는 별개입니다. 배치는 **Pipeline 및 동반 Skill 변경 범위를 함께 안내하고 승인**을 받으며 기본적으로 `--no-skill`을 붙이지 않습니다. 직접 편집한 Skill 사본은 CLI가 보존하도록 설계되어 있으나 실제 활성 경로와 인식 상태는 확인해야 합니다. 명시적인 별도 관리가 필요한 경우에만 수동 명령의 `--no-skill`을 검토합니다.

**Editor 호환성:** `6000.5.0~6000.5.2`에서는 Pipeline 패키지가 실행되지 않으므로 배치는 해당 버전에서 설치·업그레이드를 건너뜁니다. `6000.5.3f1` 이상 Editor 준비는 별도 작업이며 `--force`로 우회하지 않습니다.

**Codex:** `codex` 실행 파일 및 Plugin과 Unity Skill 표시 상태를 확인합니다. VS Code Codex 확장과 명령줄 `codex` CLI는 환경이 다를 수 있습니다. Plugin·Skill의 설치는 별도의 `Codex` 메뉴로 실행하며 `unity setup codex --dry-run`과 사용자 승인이 선행합니다. CLI를 찾을 수 없다고 VS Code 확장이 설치되지 않았다고 판단하지 않습니다. Codex CLI 자체를 자동 설치하지 않습니다. CLI의 최신 Stable 점검·선택적 업데이트는 별도 [`CodexCLIUpdate.bat`](CodexCLIUpdate.bat)에서만 수행하며, 현재 Codex 세션을 자동 재시작하지 않습니다.

**Unity MCP:** Codex MCP 목록과 `unity mcp configure codex --dry-run`의 예정 설정을 확인한 뒤 별도 승인을 받아 적용합니다. 재등록 시 `--tool-groups`가 추가될 수 있습니다. Unity CLI `1.0.1`부터 `--tools`와 `--exclude-tools`는 Editor 명령 그룹 전체에도 적용되므로 기존 허용·제외 목록을 확인하세요. 등록 후 Codex를 재시작하고 노출된 도구 목록과 읽기 전용 Unity MCP 호출을 검증합니다. [도구 규칙](../MD/UNITY_TOOLING.md#5-unity-mcp-등록-확인과-보완)

**CLI 1.2.0 통합 진단:** `Check`, `Setup`, `All`에서는 설치된 CLI가 1.2.0 이상이고 사용 가능할 때 `unity preflight`를 읽기 전용으로 실행합니다. 로그인·조직·라이선스·설치된 Editor·약관 상태를 조회합니다. **종료 `0`은 조회 성공이지 로그인·라이선스 준비 완료가 아닙니다.** 종료 `19`는 일부 항목, `6`은 전 항목의 조회 실패입니다. 비밀번호 입력·라이선스 활성화·Editor 설치는 수행하지 않습니다. 이 단계는 CLI 1.1.x 이하에서는 생략합니다.

**폐기 경고:** CLI 1.2.0부터 `editor_status` 같은 구형 명령에는 대체 구문이 안내됩니다. 지원되는 Pipeline에서는 `editor status` 등 그룹 기반 명령을 사용합니다. CI에서 `UNITY_CLI_DEPRECATIONS=error`를 선택적으로 켜면 사전 폐기 검출을 실패(`DEPRECATED_USAGE`, 종료 `2`)로 처리할 수 있으나 배치는 PC 전역 설정을 변경하지 않습니다.

### Unity CLI 1.3.0 이후 Skill 버전·수정본 진단

- `Check` 및 다른 사전 점검에서 **1.3.0 이상**이라면 `unity skill list --format json`으로 설치된 Skill의 `version`, `modified`, `current`, `behind`를 읽기 전용으로 확인합니다. 사용자 변경을 감지하거나 폐기된 이름을 발견하면 경고하지만, **자동 삭제·재설치·갱신을 수행하지 않습니다**. 설치 목록의 JSON 구조를 파악하지 못한 경우 경고하고 추측으로 최신이라 표시하지 않습니다.
- 구버전 CLI에서는 이전 `unity skill install --list` 조회 방식이 유지됩니다. `unity skill refresh --dry-run --format json`은 가능할 때 예정 상태만 조회하며, 실제 갱신과 별개의 명령입니다.
- CLI 1.3.0의 UI Skill은 `create-ui`입니다(이전 `ui`, `ui-imgui`, `ui-ugui`, `ui-uitk`). Skill 이름 변경: `2d-pixel-perfect`→`configure-2d-pixel-perfect`, `asset-transformer-toolkit`→`import-and-optimize-cad-models`, `audio-setup-mixers`→`route-audio-to-mixer-groups`. `instrument-game-telemetry`, `light-scene`, `transform-cli`도 설치 대상에 추가됩니다.
- 변경된 Skill 이름을 실제로 교체하려면 **사용자 변경본 백업 → 설치 경로 확인 → 사용자 승인 → 은퇴 Skill uninstall 및 대체 Skill install** 순서를 따릅니다. 설치 도구가 변경본을 보존하도록 설계되어 있어도 개별 복사본과 클라이언트 활성화는 별도로 확인합니다.
- Cloud Build 대상 생성/변경의 잘못된 JSON 본문은 1.3.0부터 서버 호출 전에 종료 `2`와 `data.fields`로 보고됩니다. Unity 7.0 Editor의 일부 `editor dialog`/`lifecycle` JSON은 `data`에 직접 들어갈 수 있으므로 기존 `data.output`만 기대하는 파서는 수정해야 합니다. 상세 규칙은 [UNITY_TOOLING.md](../MD/UNITY_TOOLING.md)에 정리되어 있습니다.

### Unity CLI 점검 및 호환성

- `Check`는 `unity skill refresh --help`에서 `--dry-run`을 확인할 수 있을 때 `unity skill refresh --dry-run --format json`으로 갱신 예정 상태를 조회합니다. 결과에서 `would-update`, `would-skip`, `would-prune`과 충돌 여부를 확인합니다.
- `Codex` 메뉴에서는 `unity setup codex --dry-run`으로 설치 대상과 적용 범위를 확인한 뒤 승인받습니다. 의존 Plugin과 라이선스 확인은 [도구 규칙](../MD/UNITY_TOOLING.md)의 Plugin·Skill 절차를 참고하세요.
- Unity CLI 실패 시 **진단 힌트**를 표시합니다. 1.3.0+ Cloud Build `targets create/update`의 로컬 본문 오류는 종료 `2` 및 `data.fields`를 먼저 확인합니다. 1.1.0의 `EDITOR_CONNECTION_LOST`(종료 `6`)는 실행 여부를 확인한 후 재시도해야 합니다. CLI 1.2.0의 Cloud Build·Automation HTTP 5xx도 `AUTOMATION_SERVER_ERROR`(종료 `6`)로 분류되며 연결 실패·408/429는 `7`입니다. 모달 창 차단은 `18`, 없는 Editor·리소스는 `11`, `preflight` 일부 조회 실패는 `19`입니다.

## 4. 안전 정책 및 제한

- `Check`는 설치·업데이트·파일 쓰기·Git 작업을 수행하지 않습니다. 단, Unity Editor 상태 조회나 명령 출력에는 로그인·네트워크·Editor 실행 상태가 영향을 줄 수 있습니다.
- 기존 CLI의 stable 전환·갱신은 `Setup` 또는 `All` 선택에 포함됩니다. 신규 설치, Pipeline 패키지 및 1.1.0 동반 Skill 변경, Codex Plugin·Skill 별도 설정, MCP 등록은 해당 실행 단계에서 `y` 또는 `yes`로 승인합니다.
- Unity CLI 설치용 온라인 스크립트는 공식 HTTPS URL에서 다운로드하나, 다운로드 파일을 신뢰할 수 있는지 보안 정책에 따라 직접 검토해야 합니다. 이 도구는 게시자 디지털 서명을 독립적으로 검증하지 않습니다.
- Unity CLI가 실행 가능해도 Unity Editor 연결이 보장되지는 않습니다. Editor가 실행 중이고 Pipeline 로딩·컴파일이 끝나야 연결을 확인할 수 있습니다.
- `unity auth login`은 사용자가 필요할 때 직접 실행합니다. 비밀번호·토큰을 이 스크립트에 입력하거나 파일에 저장하지 않습니다.
- 이 스크립트는 Unity Hub, Unity Editor, Git, Codex CLI 자체를 자동 설치하거나 버전을 강제 변경하지 않습니다.
- 기존 `MD/UNITY_TOOLING.md`의 정책을 대체하지 않습니다. 특히 조직의 버전 고정·업데이트 금지, 권한 정책을 존중하세요. 이 스크립트의 확인 메시지는 명령별 실행 승인용입니다.
- 이 스크립트는 **Windows 환경에서 실 실행 검증을 완료하지 않은 배포 파일**입니다. 처음에는 `-Action Check`로 결과를 확인한 다음 별도 테스트 Unity 프로젝트에서 `Setup`을 실행하는 것을 권장합니다.
- `preflight` 출력에는 계정·조직·라이선스 관련 정보가 포함될 수 있습니다. 콘솔 로그를 공유하기 전 민감한 내용을 검토하세요.

## 5. 작업 완료 후 점검

```powershell
unity --version
unity preflight  # Unity CLI 1.2.0 이상에서 지원
unity pipeline editors --format json
unity status --project-path "D:\Dev\MyUnityProject" --format json
codex mcp list
unity skill list --format json  # CLI 1.3.0 이상, 사용자 수정본/버전 확인
unity skill refresh --dry-run --format json  # 지원 시 미리보기만
```

실제 Unity Editor에서 패키지 설치·컴파일 완료를 확인하고, VS Code Codex 확장의 새 세션에서 Plugin·Skill 인식 및 MCP 읽기 전용 도구 호출을 점검하세요. 도구는 Git commit/push를 자동 실행하지 않습니다.

공식 참고:
- [Unity CLI 설치 및 사용](https://docs.unity.com/en-us/unity-cli/use-unity-cli)
- [Unity CLI 릴리스 노트](https://docs.unity.com/en-us/unity-cli/release-notes)
- [Pipeline 패키지 설치](https://docs.unity.com/en-us/unity-cli/unity-pipeline/unity-pipeline-package)
- [Unity 공식 Agent Skill / Codex 연동 안내](https://github.com/Unity-Technologies/unity-agent-plugin)
