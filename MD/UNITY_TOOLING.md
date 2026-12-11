# Unity CLI · MCP · Pipeline 사전 점검 규칙

이 문서는 [AGENTS.md](../AGENTS.md)가 참조하는 Unity 도구 관리 상세 지침이다. 실제 Unity 작업 세션의 최초 점검과 필요한 재점검 절차를 정의한다. 파일 자체가 명령을 실행하거나 백그라운드에서 업데이트하지는 않는다. AGENTS.md는 Unity 프로젝트 루트에 두고 이 문서는 프로젝트 루트의 MD/ 폴더에 둔다. 아래 명령은 별도 표시가 없으면 Unity 프로젝트 루트에서 실행한다.

## 1. 목적과 실행 시점

- 세션 시작 후 첫 실제 Unity 프로젝트 구현·수정·실행·검증 작업 전에 전체 점검을 한 번 수행한다. 문서 작성·검토·수정이나 일반적인 설명 요청만으로 점검·설치·업데이트를 실행하지 않는다. 사용자가 도구 점검을 직접 요청하면 해당 범위를 수행한다.
- 같은 세션에서는 새로운 작업 지시, 후속 수정 요청, 프로젝트 전환만으로 전체 점검이나 최신 버전 조회를 반복하지 않는다.
- 이후 재점검은 Unity CLI/MCP/Editor 연결 오류가 발생하거나 사용자가 직접 점검을 요청한 경우에만 수행한다. 연결 오류는 관련 항목부터 확인하고, 버전 조회·업데이트는 오류 해결에 필요한 경우에만 진행한다. 직접 요청은 사용자가 지정한 범위를 따른다.
- resume으로 같은 대화를 이어갈 때는 이전 점검 기록을 유지한다. 기록이 있으면 재점검하지 않고, 기록이 없으면 첫 실제 Unity 작업 전에 한 번 수행한다. 대화 요약이나 컨텍스트 정리는 새 세션으로 간주하지 않는다.
- 점검 시각, 대상 프로젝트, 확인한 버전과 완료·미완료 항목을 대화·세션 요약에 남긴다. 이를 위해 별도 점검 파일이나 HTML 이력을 자동 생성하지 않는다. 미완료 항목도 매 요청마다 자동 재시도하지 않으며, 위 재점검 조건을 따른다.
- 프로젝트를 전환하면 작업 대상 경로는 반드시 확인하되 전체 사전 점검을 자동 실행하지 않는다. 다른 프로젝트의 Pipeline 점검 결과를 현재 프로젝트의 결과로 재사용하지 않는다.
- 설치·업데이트·연결 복구 직후의 검증은 해당 점검 절차의 일부이므로 완료까지 수행한다.
- 최신 버전 번호를 문서에 고정하지 않는다. 실행 시 공식 업데이트 정보와 패키지 레지스트리를 조회한다.
- 정상적인 CLI/Pipeline 설치·업데이트 및 누락된 Unity MCP 등록은 이 지침에 따라 진행한다. 사용자가 업데이트 금지나 특정 버전·커밋으로 재현을 지시하면 그 지시를 우선하고, 보류 항목을 보고한다. 실행 환경의 권한 제한이나 조직 정책을 우회하지 않는다.
- 업데이트 대상은 Unity CLI, CLI 내장 Unity MCP, 현재 프로젝트의 com.unity.pipeline이다. Unity Editor, Hub, Codex 및 다른 프로젝트·패키지의 업그레이드는 별도 작업이다. **Codex CLI 자체는 3.2절의 별도 세션 안전 정책으로 관리**하며, 실행 중인 Codex 세션에서 자동 최신화하지 않는다.

## 2. 공통 원칙

1. 현재 프로젝트 절대 경로를 확정한다. Assets, Packages/manifest.json, ProjectSettings/ProjectVersion.txt를 확인한다.
2. AGENTS.md에서 적용 조건을 확인하고 READ.md의 안내에 따라 필요한 상세 문서를 읽는다. 파일 수정은 FILE.md, 실제 프로젝트 파일 변경의 기록은 HISTORY.md, Git 처리는 GIT.md, 에셋 변경은 UNITY_ASSET_RULES.md, 빌드 작업은 BUILD.md가 각각 담당한다. 이 문서는 해당 규칙의 우선순위를 변경하지 않는다. 누락된 문서는 존재한다고 가정하지 않고 보고한다.
3. Git 저장소이면 작업 전 `git status`와 `git diff --stat`로 기존 변경을 확인한다. 기존 변경을 덮어쓰거나 되돌리지 않는다.
4. 명령마다 종료 코드와 출력을 확인한다. 앞 단계 실패를 숨긴 채 뒤 명령을 일괄 실행하지 않는다.
5. 아래 명령이 설치 버전에서 지원되는지는 `--help`로 확인한다. 존재하지 않는 옵션·JSON 필드·패키지 이름을 추측하지 않는다.
6. 최신 조회 실패는 “최신”이 아니라 “확인 불가”로 보고한다. 캐시만으로 온라인 최신 확인을 완료했다고 판단하지 않는다.
7. Unity CLI 신규 설치와 기존 설치의 갱신은 공식 최신 stable 릴리스를 사용한다. 프리릴리스가 설치돼 있으면 4절에 따라 stable로 전환한다. Pipeline은 공식 레지스트리에서 CLI가 선택하는 최신을 사용한다. experimental 패키지 버전이 선택되면 결과에 표시한다.

## 3. 실행 환경과 설치 확인

Windows PowerShell 예시다. **실제 Unity 프로젝트 루트에서 실행**한다. Unity 프로젝트가 VS Code Workspace나 Git 저장소의 하위 폴더에 있다면 먼저 그 프로젝트 루트로 이동한다. 현재 폴더를 확인하지 않고 다른 프로젝트에 명령을 실행하지 않는다.

```powershell
# 실행 전: VS Code 터미널을 실제 Unity 프로젝트 루트로 이동한다.
$UnityProjectRoot = (Get-Location).ProviderPath

$requiredPaths = @(
    'Assets',
    'Packages/manifest.json',
    'ProjectSettings/ProjectVersion.txt'
)
foreach ($relativePath in $requiredPaths) {
    $targetPath = Join-Path $UnityProjectRoot $relativePath
    if (-not (Test-Path -LiteralPath $targetPath)) {
        throw "Unity 프로젝트 루트가 아닙니다. 누락: $targetPath"
    }
}

Set-Location -LiteralPath $UnityProjectRoot
Get-Command unity -All -ErrorAction SilentlyContinue
Get-Command codex -All -ErrorAction SilentlyContinue
```

- CLI와 IDE가 같은 Windows/WSL 환경 및 같은 Codex 설정을 쓰는지 확인한다. WSL에 등록한 설정만 보고 Windows 확장 등록을 완료했다고 판단하지 않는다.
- unity가 없으면 Unity 공식 Windows 설치 방법 또는 [설치 배치 파일](../Batch/UnityCodexSetup_README.md)을 사용해 최신 stable을 설치한다. 정식 릴리스의 가용성을 확인한 뒤 설치한다.
- 설치 후 새 셸에서 경로와 버전을 다시 확인한다. 여러 unity 실행 파일이 있으면 실제 호출되는 경로와 업데이트된 경로가 같은지 확인한다.
- codex 실행 파일이 없더라도 IDE 확장이 없는 것은 아니다. 공식 Plugin 및 MCP 설정은 IDE의 실제 실행 환경에서 확인하며, CLI 검증 불가는 별도로 보고한다.
- 이 문서는 도구 점검 지침이다. Unity 공식 Codex Plugin의 신규 설치 또는 재설치는 `AGENTS.md` 3절에 따라 별도 사용자 요청·승인이 필요하며, 사전 점검을 계기로 자동 설치하지 않는다.

### 3.1. Unity CLI 1.2.0 통합 진단 (`preflight`)

CLI 버전을 확인한 후 1.2.0 이상에서 `unity preflight`로 로그인 계정·조직·라이선스·설치된 Editor·Editor 약관 상태를 **읽기 전용**으로 확인할 수 있다. CLI 업데이트와 별도로 인증·라이선스 설정을 임의로 변경하지 않는다.

```powershell
unity preflight
```

- **종료 0**은 섹션 조회가 완료됐다는 뜻이다. 로그아웃·라이선스 누락도 정상 조회 결과일 수 있으므로 각 섹션의 실제 상태를 평가한다.
- **종료 19**는 일부 섹션 조회 실패, **종료 6**은 모든 섹션 조회 실패이다. 조회 가능한 결과를 유지하면서 미확인 항목은 개별 상태 명령으로 확인한다.
- 계정·조직·라이선스 정보가 담긴 출력은 민감할 수 있으므로 로그·History·Git에 원문을 자동 저장하지 않는다.

### 3.2. Codex CLI Stable 확인·업데이트 (Unity CLI와 별도 관리)

- Codex CLI는 **현재 작업을 수행 중인 에이전트 자체**이므로 4절의 Unity CLI/Pipeline 자동 최신화 대상이 **아니다**. 작업 중 `codex update`를 실행하거나 실행 중인 Codex 프로세스를 강제 종료·자동 재시작하지 않는다.
- Codex CLI 확인은 **새 Codex 세션 시작 전 유지보수 시점**, 사용자가 직접 요청한 경우, 또는 Codex CLI의 호환성 오류·업데이트 안내가 실제로 나타난 경우에만 수행한다. 기존 실행 중인 Unity 구현 작업마다 반복 조회하지 않는다.
- Codex 시작 시 업데이트 배너는 기본 Codex의 `check_for_update_on_startup` 기능으로 표시될 수 있다. **알림은 설치 완료나 즉시 업데이트 의무를 의미하지 않는다.** 설정 파일의 이 항목은 사용자 정책을 확인한 뒤 관리하며 이 템플릿이 자동으로 수정하지 않는다.
- Windows 전용 독립 도구 [`Batch/CodexCLIUpdate.bat`](../Batch/CodexCLIUpdate.bat) 및 [사용 설명서](../Batch/CodexCLIUpdate_README.md)를 제공한다. 기본 `-Action Check`는 읽기 전용, `-Action Update`는 모든 Codex 세션 종료 후 **별도 터미널에서 사용자 명시적 승인 하에만** 실행한다.
- 실제 Codex CLI는 `Get-Command codex -All`, `codex --version`으로 확인한다. 공식 GitHub `openai/codex`의 `releases/latest`를 최신 **Stable 후보**로 확인하며, 온라인 조회 실패나 불명확한 태그는 `확인 불가`로 보고한다. 프리릴리스·설치 경로 중복·버전 고정 및 조직 정책을 자동 변경하지 않는다.
- 설치 방식마다 업데이트 방법이 다를 수 있다. 확인된 설치본이 지원하는 `codex update`를 사용하며, 지원하지 않으면 **자동으로 npm/winget/Store/설치 스크립트로 갈아타지 않고** 공식 가이드와 실제 설치 방식에 따라 별도 조치한다. 사용자 PC의 VS Code 확장·Codex 데스크톱 앱·앱 번들 런타임은 CLI 업데이트와 구분한다.
- 업데이트 전 실행 중인 Codex 프로세스와 작업·미저장 상태를 확인하고, 완료 후 **새 PowerShell에서** `codex --version`을 재검증한다. 이전 대화는 사용자가 필요할 때 `codex resume`으로 다시 열 수 있지만 세션의 실행 중 작업이나 앱·MCP 연결이 동일하게 복원된다고 보장하지 않는다.
- 이 관리 규칙은 **Codex가 자신을 실행 중인 세션에서 업데이트·종료·재시작하라는 지시가 아니다.** 업데이트 알림이 발견되어도 현재 사용자 작업은 가능한 범위에서 마치고, 업데이트 보류 또는 확인 불가 상태를 보고한다.

Windows PowerShell에서 실제로 **Codex CLI 작업을 시작하기 전** 별도 터미널로 점검하는 예시:

```powershell
# TemplateMD 저장소 루트에서 실행
.\Batch\CodexCLIUpdate.bat -Action Check

# 기존 Codex 세션을 안전하게 종료한 후 유지보수 시점에만 실행
.\Batch\CodexCLIUpdate.bat -Action Update
```

공식 참고: [Codex CLI 명령어](https://learn.chatgpt.com/docs/cli/reference), [Codex GitHub Releases](https://github.com/openai/codex/releases/latest), [0.177.0 릴리스 노트](https://github.com/openai/codex/releases/tag/rust-v0.177.0), [0.176.0 릴리스 노트](https://github.com/openai/codex/releases/tag/rust-v0.176.0), [0.175.0 릴리스 노트](https://github.com/openai/codex/releases/tag/rust-v0.175.0), [Codex CLI 한국어 HTML 가이드](../Codex_CLI_명령어_가이드.html).

### 3.3. Codex CLI 0.175.0 이후 명령·설정 호환성

> 검토 기준: 2026-12-09에 공개된 [Codex CLI 0.175.0 공식 릴리스](https://github.com/openai/codex/releases/tag/rust-v0.175.0). 이 절은 **Codex CLI** 변경사항이며 Unity CLI 1.3.0의 `unity ...` 명령과 혼동하지 않는다.

- **삭제된 최상위 명령:** Codex CLI 0.175.0에서는 `codex cloud`와 `codex apply`를 제거했다. 기존 BAT·PowerShell·CI·Harness에서 두 명령(예: `codex cloud list`·`codex cloud exec`)을 호출하면 중단될 수 있다. 비대화형 **Cloud 작업 실행**은 `codex exec --cloud`로 이전하고, 과거 `codex apply`의 로컬 변경 적용을 다른 명령이 동일하게 지원한다고 추측하지 않는다. 적용 절차는 새 공식 도움말을 확인한다.
- **Cloud 작업의 선행조건:** `codex exec --cloud`는 저장된 ChatGPT 인증을 사용하며, `--cloud-env`로 Cloud 환경을 지정하거나 현재 GitHub origin에서 프로젝트를 추론할 수 있다. 기존 Cloud 스레드도 식별자(UUID)로 재개할 수 있으나, 정확한 인수와 지원 범위는 설치된 `codex exec --help`를 확인한다. `--json`은 JSONL 스트리밍에 사용한다. 입력·승인 요구 또는 완료 결과 복원 실패 시 비대화형 호출이 오류로 끝날 수 있으므로 **종료 코드와 이벤트 결과를 확인하고, 이미 제출된 작업을 무조건 다시 실행하지 않는다.**
- **로컬 Unity와 Cloud 구분:** Cloud 실행은 사용자 PC에서 실행 중인 Unity Editor에 자동으로 연결되지 않는다. `unity status`, `unity command` 및 로컬 컴파일·콘솔·EditMode/PlayMode 테스트를 Cloud 실행 결과만으로 통과 처리하지 않는다. 로컬 Unity의 검증·Git 전달은 이 문서와 `BUILD.md`·`GIT.md`를 유지한다.
- **`-c` / `--config` 제한:** 0.175.0부터 두 옵션은 **폐기 예정(deprecated)**이며 허용된 *레거시 설정 키*로만 제한된다. 허용되지 않은 키는 `--strict-config`를 사용하지 않아도 오류가 날 수 있다(일부 app-server 경로는 별도 처리). 새로운 설정이나 범용 TOML 덮어쓰기를 `-c KEY=VALUE`에 의존하지 않는다. 옵션으로 제공되는 값은 해당 전용 플래그를 사용하고, 지속 설정은 사용자/프로젝트의 `config.toml`을 **현재 내용·우선순위·적용 경로 확인 후** 변경한다. **대문자 `-C`(작업 디렉터리 지정)는 소문자 `-c`와 서로 다른 옵션**이다. 기존 `-c` 명령을 무조건 실패나 무조건 지원으로 판정하지 말고, 실제 허용 키와 종료 코드를 확인한다.
- **TUI·Git·Plugin 개선:** `[tui]`의 `max_conversation_width = 100`은 선택적 화면 너비 제한이며 사용자 요청 없이 설정을 변경하지 않는다. `/diff`는 하위 폴더에서도 Worktree 전체의 Staged·Unstaged·Untracked 변경을 보여 주지만 **Stage 범위/변경 소유권/Push 안전 검증을 대체하지 않는다.** Agent Plugin의 `plugin.json` Hook 선언은 기존 Hook 승인 정책에 따르며 자동 권한 확대 또는 Hook 설치를 허용하지 않는다.

변경 전 사용 명령 확인(별도 업데이트·배포·설정 변경 없음):

```powershell
codex --version
codex --help
codex exec --help
codex plugin --help
```

관련 공식 근거: [릴리스 노트](https://github.com/openai/codex/releases/tag/rust-v0.175.0), [Cloud exec 도입 PR #65586](https://github.com/openai/codex/pull/65586), [설정 옵션 제한 PR #65357](https://github.com/openai/codex/pull/65357). 사용자 PC의 실제 Codex CLI·Cloud 인증·Unity Editor 연결 상태를 이 문서 수정만으로 검증했다고 표시하지 않는다.

### 3.4. Codex CLI 0.176.0~0.177.0 승인·JSONL·Hook·관측 호환성

> 검토 기준: [Codex CLI 0.176.0](https://github.com/openai/codex/releases/tag/rust-v0.176.0) 및 [0.177.0](https://github.com/openai/codex/releases/tag/rust-v0.177.0) 공식 릴리스. 아래 기능은 Codex CLI·TUI 및 연결 서비스의 변경사항이다. Unity CLI/Unity Editor의 버전이나 프로젝트 검증 결과와 혼동하지 않는다.

#### 3.4.1. 승인 요청 대상과 기존 TemplateMD 설정 (0.176.0)

- 0.176.0부터 **승인 요청의 기본 처리 대상은 사용자 직접 검토**이다. 자동 검토를 계속 선택하려면 `approvals_reviewer` 설정을 명시적으로 확인한다. 현재 이 템플릿의 `.codex/config.toml`에는 `approval_policy = "on-request"` 및 `approvals_reviewer = "auto_review"`가 이미 명시되어 있으므로 **0.177.0 호환성만을 이유로 임의 변경하거나 삭제하지 않는다.**
- 자동 검토 설정이 존재한다는 사실만으로 현재 실행 중인 세션·IDE 확장·Cloud 환경에 동일하게 적용된다고 단정하지 않는다. 새로운 세션에서 `/status` 또는 `/debug-config` 등 설치본이 제공하는 실제 상태 확인 기능으로 **설정 계층, 실제 승인 담당 및 Sandbox 적용값**을 확인한다.
- 사용자 직접 승인·자동 검토·도구별 권한 및 조직 정책은 서로 다른 제어 계층이다. 자동 검토가 켜져 있어도 파괴적 변경, 다른 프로젝트 변경, 보안 우회, 사용자 승인 범위 밖의 작업을 자동 허용하지 않는다. `AGENTS.md`의 권한 규칙과 `GIT.md`의 Stage·Commit·Push 안전 기준을 유지한다.
- 0.176.0의 선택적 `config_tools` 기능은 활성화된 환경에서 **추론 강도·서브에이전트 제한**을 세션별로 수정하거나 기본값으로 저장할 수 있다. 실제 기능 활성화 여부를 확인하고, 모델 제안만으로 저장된 사용자 설정이나 권한을 변경하지 않는다. 기존 3.3절의 `-c` / `--config` 제한을 우회하는 용도로 간주하지 않는다.

#### 3.4.2. `codex exec --json` 출력과 Harness 파서 (0.176.0)

- `codex exec --json`의 JSONL 출력에 **메시지 진행 단계(message phases)** 및 **하위 에이전트 생성(subagent creation)** 이벤트가 추가됐다. 이전 이벤트 집합만 허용한 Harness·CI·PowerShell 파서는 신규 이벤트의 존재를 이유로 전체 실행을 무조건 실패시키지 않는다.
- JSONL은 **한 줄에 JSON 객체 하나**인 스트림으로 취급한다. 각 이벤트의 `type`·데이터 구조는 실제 설치본의 출력과 공식 문서를 기준으로 확인한다. 새 이벤트나 선택 필드가 나타나면 가능한 범위에서 안전하게 처리하며, 알 수 없는 이벤트는 민감정보를 제외해 기록하고 이후 검토 대상으로 분류한다. **모든 이벤트에 특정 필드가 있다고 가정하거나 출력 문자열만으로 파싱하지 않는다.**
- **작업 실행 성공**, **서브에이전트 생성**, **최종 답변 출력**, **Unity 컴파일/테스트 통과**는 서로 다른 상태다. 종료 코드와 명시적 작업 결과, 필요 시 `BUILD.md`에 따른 Unity 테스트를 각각 검증한다. 비대화형 승인·인증 실패나 Git 리뷰 대상 확인 실패(0.176.0의 `codex exec review` 종료 오류 포함)를 종료 코드와 오류 로그로 구분한다.
- 자동화 로그에는 인증 토큰, MCP 자격증명, 사용자 입력, 프로젝트 비밀정보 및 민감한 경로를 평문으로 수집하지 않는다. 로그 보관·공유·Git 추적은 기존 보안 정책에 따른다.

#### 3.4.3. Cloud Plugin·MCP·Windows 환경 (0.176.0~0.177.0)

- 0.177.0의 `/plugins`는 **Cloud에서 설치된 ChatGPT Plugin을 검색·자동완성하여 멘션**할 수 있는 기능이다. 터미널의 `codex plugin` 계열이나 Unity CLI의 `unity plugin` 계열과 구분한다. Cloud에 Plugin이 보이는 사실만으로 로컬 Windows/Unity Editor Plugin 설치, Skill 활성화, MCP 연결 또는 권한 승인까지 완료됐다고 판단하지 않는다.
- 0.176.0부터 HTTP·stdio discovery를 거부하는 일부 구형 MCP 서버 연결과 Windows의 깊은 저장소 경로에서 Plugin 설치를 개선했다. 실제 실패 증상이 있으면 `codex mcp list`, `codex plugin list`, 공식 진단 로그 및 해당 도구의 설치 상태를 확인한다. 문제 재현 없이 무조건 재등록·재설치하지 않는다.
- 0.177.0에서는 느린 환경의 **프로젝트 지침 로딩에 최대 5분**을 허용하도록 개선했다. 이는 모든 외부 Plugin/Unity MCP 연결이 5분 안에 성공한다는 보장이 아니며, 지침 로딩이 됐다는 사실만으로 Unity 작업 검증이 끝난 것이 아니다.

#### 3.4.4. Hook·Worker Sandbox·관측 신호 (0.177.0)

- 0.177.0에서 **Hook 제어 셸·패치 인수가 모델 메타데이터로 유출되는 문제**가 수정되고, Worker 재개 시 Workspace 메타데이터에 대한 Sandbox 보호가 유지되도록 개선됐다. Hook이 등록되었거나 Worker가 재개됐다는 사실을 권한 승격 또는 자동 테스트 성공으로 판단하지 않는다.
- **관리형 OpenTelemetry Gateway**를 통한 로그·메트릭·Trace 내보내기가 추가됐다. 기존 인증 활용은 실제 관리형 Gateway 및 조직 정책이 허용되는 경우에 한정된다. 수집 대상과 전송 범위, 자격증명·민감정보 처리, 보존 정책 및 비용을 확인하지 않고 이 템플릿의 `config.toml`에 exporter를 자동 추가하거나 활성화하지 않는다.
- 대화·사이드 채팅·Command Center 간 전환, Ctrl/Vim 입력 및 Worker 복구 안정성이 향상되더라도 **세션·MCP 연결·Unity Editor 검증 상태가 완전히 복원된다고 가정하지 않는다.** 필요한 경우 해당 프로젝트의 현재 상태만 읽기 전용으로 재확인한다.

읽기 전용 호환성 점검 명령 예시(실제 자동화 실행·환경 설정 변경은 포함하지 않음):

```powershell
codex --version
codex --help
codex exec --help
codex features list
codex mcp list
codex plugin list
```

관련 공식 근거: [0.176.0 릴리스](https://github.com/openai/codex/releases/tag/rust-v0.176.0) · [0.177.0 릴리스](https://github.com/openai/codex/releases/tag/rust-v0.177.0). 이 문서 추가는 사용자 Windows PC의 CLI 업데이트, Cloud 인증 확인, MCP 연결 및 Unity Editor 테스트 실행을 의미하지 않는다.

## 4. Unity CLI 최신 확인 및 업데이트

독립 유지보수용 Windows BAT는 [`Batch/UnityCLIUpdate.bat`](../Batch/UnityCLIUpdate.bat)와 [사용 설명서](../Batch/UnityCLIUpdate_README.md)를 참고한다. 기본 `-Action Check`는 읽기 전용이며, `-Action Update`는 사용자의 명시적 동의를 받은 후 Unity CLI Stable만 업데이트한다. Editor·Pipeline·Plugin·Skill 갱신은 별도 절차다.

현재 실행 파일의 버전과 채널을 확인한다. 지원되는 경우 `unity diagnose update --format json`으로 설치 방식과 업데이트 명령도 확인한다.

```powershell
unity --version
unity version --format json
unity self-update --help
```

`--channel`과 `--check`가 지원되면 설치된 채널과 관계없이 stable 후보를 조회한다.

```powershell
unity self-update --check --channel stable --format json
```

- `version`의 `data.version`·`data.channel`과 업데이트 조회의 `data.currentVersion`·`data.latestVersion`을 확인한다. 최신 stable 후보가 확인되면 최초 도구 점검 및 배치의 `Setup`에서 아래 명령을 실행한다. 이미 최신 stable이어도 이전에 `--target <버전>`으로 고정한 Unity Hub 관리 설치본을 최신판 추적 상태로 되돌리는 데 같은 명령을 사용한다.

```powershell
unity self-update --channel stable --yes --format json
```

- 조회가 실패하거나 stable 후보가 확인되지 않으면 현재 설치를 유지하고 최신 여부를 확인할 수 없다고 보고한다. 기존 stable보다 오래된 stable 후보로는 갱신하지 않는다.
- 채널별 조회를 지원하지 않는 구버전은 지원되는 읽기 전용 조회나 공식 배포 정보로 확인한다. 설치할 버전·채널을 확정할 수 없으면 업데이트를 보류한다.
- 패키지 관리자로 설치되어 자체 업데이트 대신 관리자 명령을 안내하면, 실제 설치에 사용된 관리자의 공식 업데이트 절차를 따른다. 별도 설치본을 중복 생성하지 않는다.
- 업데이트 후 `unity --version`, `unity version --format json`과 실제 실행 파일 경로를 다시 확인한다. `1.0.0`부터 업데이트 JSON이 `installed`, `installedVersion`, `appliesAfterExit`를 반환할 수 있다. 종료 후 적용으로 표시되고 새 바이너리가 아직 확인되지 않으면 **적용 대기**로 기록하고 새 터미널에서 확인한 뒤 Pipeline·MCP 작업을 재개한다. 이전·이후 버전과 채널 및 조회한 stable 후보를 기록한다.
- 실행 중인 MCP 프로세스 때문에 업데이트가 막히면 해당 클라이언트의 정상적인 MCP 재시작 절차를 이용한다. 모든 Unity/Codex 프로세스를 강제 종료하지 않는다.
- 업데이트 후 실행 중인 MCP가 새 바이너리를 사용하도록 재시작하고 연결을 다시 확인한다.
- **Unity Skill 상태와 지원 옵션을 조회**할 때는 다음 명령을 사용한다.

```powershell
unity skill --help
unity skill list --format json  # CLI 1.3.0+: installed Skill metadata
unity skill install --list    # legacy/support or install listing
unity skill sync --help
```

- `unity skill sync codex`는 해당 Codex용 Skill을 동기화하는 **별도 설정 변경 명령**이다. 사용자 요청·승인이 있으면 기존 Plugin/Skill 중복 여부와 변경 대상을 검토한 뒤 실행한다. 단, CLI 1.1.0의 Pipeline 설치·업그레이드에 동반되는 `unity-pipeline` Skill 갱신은 6절의 예외로 구분한다.
- 도움말에 명령이 없는 오래된 CLI는 공식 설치 안내를 확인하여 갱신하고, 변경된 명령 체계에 맞춰 이후 절차를 수행한다.

### 4.1. Unity CLI 1.3.0 Skill 전환 및 안전 진단

- **버전별 조회:** `unity --version`과 `unity skill list --help`로 지원 여부를 먼저 확인한다. CLI 1.3.0 이상에서는 `unity skill list --format json`에서 설치별 `version`(Unity-Technologies/skills 커밋 또는 CLI 버전), `modified`(사용자 변경 여부), `current`(현재 CLI 설치본 기준 최신 여부), `behind`(뒤처진 릴리스 추정치)를 확인한다. JSON 응답의 필드나 구조가 불명확하면 '확인 불가'로 기록한다. 조회 성공은 해당 Codex/IDE 클라이언트에서 Skill이 활성화되었다는 의미가 아니다.
- **폐기·변경된 이름:** `ui`, `ui-imgui`, `ui-ugui`, `ui-uitk`의 새 설치는 `create-ui`로 통합된다. `2d-pixel-perfect`→`configure-2d-pixel-perfect`, `asset-transformer-toolkit`→`import-and-optimize-cad-models`, `audio-setup-mixers`→`route-audio-to-mixer-groups`로 이름이 바뀌었다. 구 이름을 `--skill`에 지정하면 실패하고 대체 이름이 표시될 수 있다.
- **기존 수정본 보존:** `modified=true` 또는 사용자 편집 Skill이 발견되면 변경 내용을 백업·비교하고, 적용 클라이언트와 실제 경로를 확인한 후 별도 승인 아래 이전 이름의 `unity skill uninstall <name>`과 대체 Skill 설치를 진행한다. 이 문서나 점검 스크립트가 자동 uninstall/install/refresh하는 일은 없다. 기존 이름을 남겨두면 refresh의 'not downloaded'와 혼동될 수 있다.
- **신규 Skill:** `instrument-game-telemetry`, `create-ui`, `light-scene`, `transform-cli`을 설치 대상으로 추가한다. 필요한 것만 사용하며 설치 여부와 클라이언트 인식 상태를 구별한다.
- **Plugin 명령:** CLI 1.3.0의 `unity plugin update`는 `unity plugin upgrade`와 동일한 동작의 별칭이다. 의존 Plugin, 라이선스, 프로젝트/전역 변경 범위를 확인하고 승인 정책을 그대로 적용한다.

### 4.2. Plugin·Skill 미리보기와 결과 판정

설치된 CLI의 도움말에서 명령과 옵션을 확인하고, `--dry-run`이 지원되면 갱신 예정 상태를 조회한다.

```powershell
unity plugin --help
unity skill refresh --help
unity skill refresh --dry-run --format json
```

- `unity plugin install`·`unity plugin upgrade`는 **의존 Plugin 자동 설치**와 각 의존성의 라이선스 절차를 수반할 수 있다. JSON `warnings`에 표시되는 프리릴리스 경고, 설치 위치(전역·프로젝트 로컬), 필요한 의존 Plugin과 라이선스를 확인하고 해당 범위의 설치·갱신 승인을 받는다.
- `unity plugin upgrade`가 갱신하는 Skill은 **이미 설치된 범위**에 한정될 수 있다. 전역 Skill만 갱신한 뒤 프로젝트 로컬 Skill도 갱신되었다고 판단하지 않는다.
- `unity skill refresh --dry-run --format json`은 계획된 결과를 `would-update`·`would-skip`·`would-prune` 등으로 표시한다. 실제 `unity skill refresh --format json`의 `refreshed`·`up-to-date`·`pruned`·`skipped`·`conflict`와 구별하고 `skipReason` 등 실제 반환 필드를 확인한다. 명령 종료 코드가 `0`이어도 모든 Skill이 최신·정상 적용되었다고 결론내리지 않는다.
- `unity skill sync codex`, 단독 `unity skill refresh`, `unity setup codex` 및 Plugin 설치·업그레이드는 사용자 요청·승인 후 실행한다. **Pipeline install/upgrade가 자동 수행하는 `unity-pipeline` Skill 변경은 사전에 고지한 Pipeline 설치·업데이트 승인에 포함**한다. CLI와 `com.unity.pipeline`의 기존 최신 stable·최신 호환 버전 정책은 유지한다.

## 5. Unity MCP 등록 확인과 보완

Unity 공식 MCP 서버는 unity 실행 파일에 내장된다. 별도의 MCP 버전 업데이트를 추측해서 실행하지 않는다.

Plugin과 Skill의 설치·인식은 `AGENTS.md` 3절에 따라 확인한다. Codex에서 Unity MCP가 필요하면 `unity setup codex` 또는 `unity setup all` 실행 여부와 별개로 아래 명령을 사용해 등록 상태를 확인한다.

```powershell
codex mcp --help
codex mcp list
unity mcp configure --help
unity mcp configure codex --dry-run
```

목록과 등록 예정 설정을 비교하여 Unity 서버의 실행 경로, 인수, 활성화 상태와 적용 범위를 확인한다. 서버 이름은 실제 출력에서 찾는다. 이름이 비슷한 타사 unity-mcp를 공식 서버로 간주하지 않는다.

누락되었으면 등록한다.

```powershell
unity mcp configure codex
```

기존 등록이 낡았으면 변경 예정 내용을 확인한 다음 갱신한다. 지원되는 옵션은 도움말을 따른다. 여러 프로젝트를 사용할 때 전역 설정을 한 프로젝트로 고정하지 않는다. 프로젝트 한정 등록이 필요하면 지원 여부를 확인하여 로컬 범위를 사용한다.

Unity CLI `1.0.0`부터 Editor MCP 등록에 `--tool-groups`가 추가된다. 기존 등록은 CLI 업데이트만으로 바뀌지 않는다. 재등록 전 `unity mcp configure codex --dry-run --format json`에서 예정 인수를 확인한다. 그룹 방식으로 바뀌면 Codex에 노출되는 도구 이름이 달라질 수 있으므로 기존 도구 허용 목록과 비교한다.

Unity CLI `1.0.1`부터 MCP 서버 실행 인수인 `--tools`와 `--exclude-tools`는 `editor_playmode` 같은 Editor 명령 그룹 이름에도 적용된다. 그룹 이름을 지정하면 그 안의 모든 명령이 허용되거나 제외된다. 필터는 Codex MCP 서버의 `args`에 설정한다. `--exclude-tools`는 허용 목록보다 나중에 적용되며, `"*status*"`처럼 넓은 패턴은 연결 진단용 `unity-cli-status`도 숨길 수 있다. 기존 필터가 있다면 업데이트 후 실제 MCP 도구 목록에서 허용·제외 범위와 진단 도구를 확인한다.

Unity CLI 1.2.0부터 `unity command`·`unity run --command`의 구형 평면 명령(`editor_status` 등)은 폐기 예정 경고를 낸다. Pipeline이 지원할 경우 `editor status`처럼 **그룹+명령** 형태를 사용한다. 구형 이름은 당장은 작동하지만 다음 Major 버전에서 중단될 예정이다. Pipeline 0.9 미만은 구형 형태만 지원하므로 버전 호환성을 확인한다.

```powershell
unity command --project-path "$UnityProjectRoot" editor status
```

- 경고는 표준 오류(stderr)에 실행당 한 번 표시되며 구조화 JSON/NDJSON 출력에서는 `warnings`로 나타날 수 있다. 경고만으로 모든 명령을 실패 처리하지 않는다.
- 선택적인 CI 검증에서는 `UNITY_CLI_DEPRECATIONS=error`로 폐기 예정 명령·옵션·값·환경변수를 종료 `2` / `DEPRECATED_USAGE`로 사전 감지할 수 있다. 실행 도중 발견한 일부 경고는 실패하지 않을 수 있다. 로컬 전체에 전역 강제하지 않는다.

주의: 공식 configure 명령은 Codex의 네트워크 관련 설정도 조정할 수 있다. dry-run 및 적용 전후 차이를 검토하고, 불필요한 권한 확대나 승인 정책 변경은 하지 않는다. 환경 정책이 해당 변경을 금지하면 우회하지 말고 정확히 보고한다.

등록 후 다시 `codex mcp list`로 확인하고 IDE의 MCP 재시작 기능을 사용한다. 실제 MCP 도구 목록을 불러오고, 제공되는 읽기 전용 조회 도구를 한 번 호출한다. 등록만 확인했으면 “등록 완료 / 연결 미확인”으로 구분한다. 꺼짐 또는 권한 철회 상태를 누락으로 취급해 자동 재활성화하지 않는다.

## 6. Pipeline 설치 및 최신 확인

먼저 현재 프로젝트의 Packages/manifest.json에서 com.unity.pipeline 의존성을 확인한다. packages-lock.json과 실제 로드된 패키지도 확인하여 선언 버전과 해결된 버전을 구분한다.

최초 전체 점검에서 Unity CLI는 4절에 따라 최신 stable로 준비하고, 현재 프로젝트의 `com.unity.pipeline`은 공식 레지스트리에서 CLI가 선택하는 최신 호환 버전을 사용한다. 설치되지 않았으면 설치하고, 구버전이면 지원되는 `upgrade` 절차를 실행한다. 패키지의 `manifest.json`에 일반 버전 번호가 적혀 있다는 이유만으로 이를 명시적인 업데이트 금지로 간주하지 않는다. 다만 사용자·팀의 명시적 버전 고정 또는 업데이트 금지, 다른 출처의 의존성, Unity Editor 비호환, 최신·호환성 확인 불가, 권한 제한이 있으면 기존 예외 규칙에 따라 보류하고 보고한다. **자동 최신화를 이유로 Unity Editor·다른 패키지까지 업그레이드하지 않는다.**

Unity CLI `1.1.0`부터 `unity pipeline install`과 `unity pipeline upgrade`는 **Pipeline 패키지와 공식 `unity-pipeline` Agent Skill을 함께 설치·업데이트**한다. 대상은 실행 중인 Agent와 기존 Unity Skill이 있는 클라이언트이며, 사용자가 직접 편집한 Skill 복사본은 보존한다. 패키지 변경 승인을 요청할 때 이 Skill 동반 변경과 대상 클라이언트 범위를 함께 고지한다. 공식 `SKILL.md`를 수정하지 않는 기본 운영에서는 **`--no-skill`을 붙이지 않는다**. 사용자가 별도 관리를 요청한 경우에만 `--no-skill` 사용을 검토한다.
- `unity skill refresh`는 전역 `unity-cli` Skill만 있고 `unity-pipeline` Skill이 없었던 일부 클라이언트에 누락된 Skill을 설치할 수도 있다. 단독 refresh 실행은 여전히 별도 승인 대상이다.
- **Unity 6000.5.0~6000.5.2에서는 Pipeline 패키지가 정상 시작하지 않으므로**, CLI 1.1.0은 `PIPELINE_EDITOR_UNSUPPORTED`(종료 코드 `6`)로 파일 변경 전에 중단한다. 호환 Editor `6000.5.3f1` 이상을 준비해야 하며, Editor 자동 업그레이드나 `--force` 우회는 하지 않는다.

```powershell
unity pipeline --help
unity pipeline editors --format json
unity pipeline list-versions --format json
```

미설치인 경우:

```powershell
unity pipeline install --project-path "$UnityProjectRoot"
```

설치되어 있고 공식 최신보다 오래된 경우:

```powershell
unity pipeline upgrade --project-path "$UnityProjectRoot"
```

- Pipeline 변경 후 프로젝트의 manifest/lockfile과 `unity skill install --list`를 확인하고 실제 Codex 세션에서 `unity-pipeline` Skill의 설치·인식을 검증한다. `unity skill show --skill unity-pipeline`은 설치 전 내용 조회이며, 조회 성공만으로 설치 완료를 뜻하지 않는다. 수정본·전역·프로젝트 Skill의 활성 경로와 충돌을 구별한다.
- 최신이면 파일을 다시 쓰지 않는다. 매번 `install --force`로 덮어쓰지 않는다.
- Git/로컬/embedded 의존성이면 일반 레지스트리 설치로 강제 교체하지 않는다. 출처와 교체가 필요한 이유를 먼저 보고한다.
- 업데이트 후 Unity의 패키지 해결과 컴파일이 끝났는지 확인한다. manifest 수정 성공만으로 설치·연결 완료라고 판단하지 않는다.
- 패키지의 Editor 호환 조건을 확인한다. 호환되지 않으면 최신 버전과 설치 가능한 버전을 구분하여 보고하고, Editor를 임의 업그레이드하지 않는다.
- 호환성 조건을 확인할 수 없으면 강제 업데이트하지 않고 확인 불가로 남긴다. 기존 버전이 공식 최신보다 앞서 있거나 사용자·팀의 명시적인 버전 고정 지시가 있으면 임의 다운그레이드하지 않는다.
- packages-lock.json을 직접 조작해 설치 완료처럼 만들지 않는다. Unity가 해결한 결과를 확인한다.

## 7. 실제 Editor 연결 점검

```powershell
unity status --project-path "$UnityProjectRoot" --format json
unity pipeline editors --format json
unity command --detail full --project-path "$UnityProjectRoot" --format json
```

- CLI 1.1.0부터 Editor 대상 명령에는 가능한 한 **`--project-path`를 항상 명시**한다. CLI가 작업 폴더의 이전 대상 Editor를 기억하더라도 잘못된 프로젝트나 멀티플레이어 인스턴스를 선택하지 않도록 실제 경로를 사용한다.

대상 프로젝트가 맞는지, Editor에 연결되는지, 사용 가능한 명령 목록이 반환되는지 확인한다. MCP에서도 같은 프로젝트에 대한 읽기 전용 조회를 확인한다.

연결 실패 시 다음을 구분한다.

- 대상 Editor가 닫혀 있음
- 패키지 해결 또는 컴파일 진행 중 (`UNAVAILABLE`, 종료 코드 `17` 가능)
- 컴파일 오류 / Safe Mode (`UNAVAILABLE`, 종료 코드 `17` 가능)
- Editor가 입력을 기다리는 모달 팝업 (`AWAITING_INPUT` 또는 `EDITOR_BLOCKED_BY_DIALOG`, 종료 코드 `18` 가능)
- 다른 프로젝트 선택 또는 실행 환경 불일치
- 로컬 통신 제한 / MCP 재시작 필요

같은 오류에 대해 상태 변화 없이 전체 점검·재시작·재설치를 반복하지 않는다. 원인 수정 후 필요한 확인을 수행하고, 해결되지 않으면 오류와 가능한 작업 범위를 보고한다. 연결 실패를 이유로 무조건 재설치하지 않는다. 권한 차단을 “Editor가 실행되지 않음”으로 단정하지 않는다. 저장하지 않은 씬을 잃을 수 있는 강제 종료를 하지 않는다.

### 7.1. Editor 대기 상태와 모달 팝업 대응

| 종료 코드 | 오류 이름 | 판정·조치 |
|---|---|---|
| `0` | 성공 | 실제 명령 결과도 확인하고 진행 |
| `1` | 일반 오류·설정 쓰기 실패 가능 | `unity mcp configure` 실패 시 형식·오류 메시지 확인 |
| `2` | `INVALID_COMMAND_ARGS`, `DEPRECATED_USAGE`, CLI 1.3.0+ Cloud Build 필드 검증 등 | CLI 1.3.0의 `cloud-build targets create/update` 본문 오류는 서버 요청 전에 차단된다. 종료 `2`와 `data.fields`의 잘못된 필드를 확인한다. 이전에는 서버 거부로 종료 `6`을 반환할 수 있었으므로 자동화의 분기를 갱신 |
| `4` | `VCS_TOKEN_REQUIRED` 등 명령별 오류 | `--git-token-from-stdin` 빈 입력인지 확인, 저장된 로그인으로 대체하지 않음 |
| `6` | `EDITOR_CONNECTION_LOST`, `PIPELINE_EDITOR_UNSUPPORTED`, `AUTOMATION_SERVER_ERROR` 등 | Editor 명령 실행 여부를 확인한 후 재시도. Pipeline 호환성 검사. CLI 1.2.0 Cloud Build·Automation HTTP 5xx는 오류 이름을 확인해 재시도 범위 판단 |
| `7` | `NETWORK_UNREACHABLE` 등 | 네트워크·타임아웃·HTTP 408/429 확인. CLI 1.2.0 Cloud Build·Automation의 HTTP 5xx는 종료 `6`으로 별도 분류 |
| `11` | `NOT_FOUND`, `EDITOR_NOT_INSTALLED` 등 | 프로젝트·Editor·패키지·템플릿 등 경로와 리소스 존재 확인 |
| `12` | `EDITOR_NOT_RUNNING` | 프로젝트·인스턴스·포트와 실행 중인 Editor 연결 확인 (`data.candidates` 제공 시 조회) |
| `14` | `EDITOR_TIMEOUT` 등 | 일반 제한 시간 초과 확인. 1.1.0의 모달 대화상자 차단은 종료 `18`로 구분 |
| `17` | `UNAVAILABLE` | Editor 로딩·컴파일·리로드·Safe Mode·과도한 동시 명령 종료 확인 |
| `18` | `AWAITING_INPUT`, `EDITOR_BLOCKED_BY_DIALOG`, `PROJECTS_CLOSE_BLOCKED_BY_DIALOG` | 실제 대화상자 확인·처리 후 재시도. 임의 `--force` 종료 금지 |
| `19` | `unity preflight` 일부 조회 실패 | 읽힌 진단 항목과 누락된 항목을 구분하고 필요한 개별 상태 확인 |

- 종료 코드는 **실패한 명령, CLI 버전, 실제 오류 메시지**와 함께 해석한다.
- 1.1.0에서 `unity command`가 Editor의 리로드 중 응답 전에 연결을 닫으면 `EDITOR_CONNECTION_LOST`(종료 코드 `6`)가 반환될 수 있다. 명령이 **이미 실행됐을 수 있으므로** 상태 확인 없이 반복 실행하지 않는다. 모달 대화상자에 가로막힌 시간 초과는 종료 코드 `14`가 아니라 `18`로 구분한다.
- **CLI 1.3.0 서비스 오류:** `unity editors --releases` 조회 장애를 빈 목록·성공으로 취급하지 않는다. 연결 실패는 `7`, 제한 시간 초과는 `14`, HTTP 401/403은 `3`, 다른 HTTP 오류는 `6`으로 반환될 수 있다. `unity doctor`는 프록시를 통한 연결 검사 및 TLS/407/403/타임아웃 원인을 보고한다. 보안상 JSON의 `auth.name`·`auth.email` 필드는 제거되므로 이 필드에 의존하는 파서는 수정한다.
- 지원 Unity Editor에서 `unity pipeline editors --format json`으로 로딩·Safe Mode·엔드포인트·모달 팝업 상태를 확인한다. Editor가 로딩 중인 것을 죽거나 연결 실패한 상태로 오인하지 않는다.
- 모달 팝업이 있는 경우, **실제 명령 도움말을 확인한 다음** 다음과 같이 조회한다.

```powershell
unity command editor dialog --help
unity command editor dialog --project-path "$UnityProjectRoot"
```

- 버튼 선택은 팝업을 조회하여 **실제 ID·버튼 값과 변경 영향을 확인한 후** 수행한다. 삭제·에셋 변환·프로젝트 설정 변경 등 파괴적이거나 요청 범위를 벗어나는 응답을 자동 승인하지 않는다. 값은 출력으로 확인하며 다음 자리 표시자를 그대로 입력하지 않는다: `unity command editor dialog answer <id> <button>`.
- 지원하지 않는 Editor 버전에서는 해당 팝업 명령을 사용할 수 없다. 성공했다고 가정하지 말고 Editor 호환성·해당 기능 지원 여부를 보고한다.

### 7.2. 자동화 출력 확인

- 지원 Editor에서 `unity command --format json`은 **명령 자체의 결과**를 반환할 수 있다. `--format ndjson`은 결과를 줄 단위로 출력하며, 이 명령의 TSV는 헤더 없이 레코드를 출력한다. 파서가 읽는 필드와 헤더는 실제 출력으로 확인한다.
- **CLI 1.3.0 + Unity 7.0 Editor:** `unity command editor dialog`, `editor dialog answer`, `editor lifecycle` 성공 응답에서 `--json` 또는 `--format ndjson`을 사용하면 Editor JSON 객체가 `data`에 직접 들어간다. 실패, 다른 Editor 명령, 텍스트 응답은 기존 `endpoint`·`exitCode`·`output` 래핑을 유지한다. 파서는 두 구조를 모두 수용해야 하며 Unity 7.0 이전 Editor에서 이 명령이 지원된다고 단정하지 않는다.
- **CLI 1.3.0 Cloud Build:** `targets create`/`targets update`의 요청 본문에서 알 수 없는 필드, `***` 마스킹 값 재사용, 동일 객체 중복 키는 서버 전송 전 종료 `2`와 `data.fields`로 보고된다. `unity pipeline cloud-build project update --file <path>`가 추가되었으며 targets create/update 및 project update의 `--dry-run`은 요청 전 검증·미리보기 용도다. 다만 targets update의 미리보기에는 서비스 저장 값으로 보완될 필드가 빠질 수 있다. `--force`로 필드 검증 우회를 자동 수행하지 않는다.
- **CLI 1.3.0 CI 컨테이너:** `unity ci init --container`는 Unity 6000.7 이상, 자체 호스팅 Linux x64 Runner, Floating License Server, GitHub 변수 `UNITY_LICENSE_SERVER`가 필요하다. Windows 로컬 빌드나 기존 CI를 요청 없이 전환하지 않는다.
- `unity command`의 명령 자체 종료 코드 전달 및 스트리밍 출력을 고려한다. 텍스트 로그와 구조화 JSON이 혼합되는지 실제 출력으로 확인하여, 확인되지 않은 필드를 추측하지 않는다.
- `unity docs cache --format json`에서 목록은 `data.items`에 있다.
- CLI 1.1.0의 `unity docs toc --format json`·`ndjson`에는 문서 Markdown 변형 URL `markdownUrl`이 추가된다. 기존 `url`은 HTML URL이므로 구분한다.
- `unity pipeline install`·`unity pipeline upgrade`의 성공 결과를 TSV로 읽는 경우 헤더와 레이블이 붙은 key/value 행을 기준으로 파서를 검증한다.
- 자동화에서는 명령마다 `--format json` 또는 `--format ndjson`을 명시하고 결과 형식에 맞게 읽는다. Unity CLI `1.0.1`부터 `unity version --format tsv`와 `unity upgrade --check --format tsv` 등은 `key`·`value` 헤더가 있는 표를 반환한다. 단일 버전 문자열이 필요하면 `unity --format human --version`을 사용한다.
- Unity CLI `1.0.1`부터 `unity logs --format ndjson`의 마지막 `result`는 `data`에 페이지 정보 `total`, `nextPage`, `partial`을 반환한다. `unity commands --format json` 및 NDJSON의 각 명령에는 전체 명령 경로를 나타내는 `path`가 포함된다.
- CLI 1.2.0부터 `unity commands --format json`에는 **`data.schemaVersion`**(명령 목록 스키마의 Major 버전)이 들어간다. 자동 파서는 지원하는 스키마 버전을 먼저 검증하고, `unity commands --json`이 제공하는 인수 선택값 `choices`와 필수 옵션 `required: true`도 확인한다.
- `unity commands`와 `--grep`에는 설치된 Plugin의 명령도 포함된다. Plugin 명령은 JSON에 `source: "plugin"`과 Plugin 실행 파일 식별자를 갖는다. 명령 목록에 보인다는 이유로 권한·라이선스·실행 성공을 단정하지 않는다. `unity plugin --versions`의 `requiredRuntimeVersion`이 `null`이면 아직 버전을 조회하지 않았을 수도 있으므로 호환성 보증으로 취급하지 않는다.
- PowerShell 자동완성 원문은 `unity completion powershell`로 얻는다. Unity CLI `1.0.1`에서 `--format json`을 지정하면 생성된 스크립트는 `data.script`에 들어간다.
- 이 문서는 **점검 규칙**이며, 특정 프로젝트에 있는 자동화 스크립트를 무단 수정하거나 전체 빌드·테스트를 자동 시작하지 않는다.

### 7.3. 자동화의 인증 및 테스트 결과 확인

- `unity projects`의 Git 토큰 빈 입력, 외부 서비스 접근 실패, 시간 초과는 각각 종료 코드 `4`, `7`, `14`를 반환할 수 있다. Unity CLI와 Git CLI의 오류는 각 명령의 출력으로 판정한다.
- Editor 테스트를 MCP로 비동기 실행한 경우 완료·실패 상태와 생성된 테스트 리포트를 확인한다.

## 8. 작업 진행과 결과 보고

필수 도구가 정상이면 사용자 작업을 이어서 수행한다. 일부 점검이 막혀도 독립적으로 가능한 코드 분석·수정은 진행할 수 있다. Editor/MCP 검증이 필요한 부분은 미검증이라고 명확히 남긴다.

작업 종료 시 기존 변경과 이번 변경을 구분하고, 패키지 변경이 있으면 manifest.json 및 packages-lock.json 차이를 확인한다.

- 파일 변경 없는 점검은 대화에만 결과를 보고한다. HTML·인덱스·commit/push는 생성하지 않는다. 명시적인 기록 작성 요청은 HISTORY.md를 따른다.
- Pipeline 설치·업데이트 등으로 실제 프로젝트 파일이 변경되면 HISTORY.md에 따라 기록하고 GIT.md의 조건에 따라 Git 후처리를 수행한다. GIT.md가 없으면 명시적 지시 없이 자동 commit/push하지 않는다.
- 사용자 전역 CLI나 MCP 설정만 변경한 경우 프로젝트 파일 변경으로 간주하지 않는다. 전역 설정 파일이나 인증 정보를 프로젝트에 복사·stage하지 않는다.
- 프로젝트 로컬 MCP 설정이 변경되면 변경 범위와 민감 정보 포함 여부를 확인하고 FILE.md·HISTORY.md·GIT.md를 적용한다.
- 문서에서 정한 전체 점검을 생략하더라도 실제 작업 대상 확인, 필요한 API·패키지 정보 확인, 작업 결과 검증은 생략하지 않는다.

실제로 점검한 경우에만 결과를 다음 형식으로 짧게 보고한다. 점검하지 않은 후속 요청에서는 이 표를 반복하지 않는다. 값을 추측해서 채우지 않는다.

| 항목 | 확인 전 | 확인 후 | 판정 |
| --- | --- | --- | --- |
| Unity CLI | 실제 버전·채널 | 실제 버전·채널 | 최신 stable / 업데이트 / stable 전환 / 적용 대기 / 확인 불가 |
| Codex Unity Skill | 실제 Plugin·Skill 설치 상태 | 설치·인식 확인 결과 | Pipeline 승인에 포함된 동반 설치 / 별도 승인 갱신 / 확인 불가 |
| Unity MCP 등록 | 없음 / 있음 / 비활성 | 실제 상태 | 정상 / 보완 / 차단 |
| Unity MCP 호출 | 미확인 | 실제 조회 결과 | 연결 성공 / 실패 / 재시작 필요 |
| Pipeline | 선언·해결 버전 | 선언·해결 버전 | 최신 / 설치 / 업데이트 / 호환 불가 |
| Editor 연결 | 실제 프로젝트·상태 | 실제 조회 결과 | 정상 / 대기 / 실패 |

확인 시각, 변경 파일, 남은 조치도 함께 적는다. “이후에도 항상 최신”이라고 보장하지 않고 “이번 점검 시점에 해당 채널/레지스트리 기준 최신”이라고 표현한다.

## 9. AGENTS.md 및 상세 문서와의 관계

- AGENTS.md의 2절 문서 표와 4.1절이 이 문서의 적용 시점을 안내한다. 점검 명령은 이 문서에서 관리하여 중복을 줄인다.
- 세션 최초 1회, 이후 연결 오류 또는 명시적 요청 시에만 재점검한다는 조건은 두 문서에서 동일하게 유지한다.
- READ.md는 이 문서의 역할과 읽는 시점을 안내한다. 적용 조건 변경 시 AGENTS.md·READ.md의 요약도 함께 맞춘다.
- 도구 점검은 빌드·테스트 전체 실행이나 배포 요청을 뜻하지 않는다. 실제 검증 범위는 요청과 BUILD.md 등 해당 상세 문서에 따른다.
- 파일 형식과 변경 보존은 FILE.md, 기록 여부는 HISTORY.md, stage·commit·push는 GIT.md를 따른다. 이 문서에 별도의 Git·이력 정책을 만들지 않는다.

## 10. 공식 근거와 유지보수

- 2026-11-26에 사용자가 제공한 `unity changelog --target 1.1.0`의 내용을 기반으로 Pipeline·Skill 동반 관리, Editor 오류, 빌드 변경사항을 반영했다. 이 항목은 릴리스 노트 검토 결과이며 실제 Windows CLI·Editor 실행 검증은 아니다. 2026-11-18의 1.0.1 확인 이력은 이전 문서에 반영되어 있다.
- 2026-12-03에 사용자가 제공한 `unity changelog --target 1.2.0` 원문을 기준으로 `preflight`, 폐기 예정 경고, 명령 목록·Plugin 확장, CI/Automation 오류 처리 변경을 반영했다. 실제 Windows CLI 1.2.0·Editor 연결 실행 검증을 완료했다는 뜻은 아니다.

- 2026-12-04에 사용자가 제공한 `unity changelog --target 1.3.0`을 기준으로 Skill 이름 변경, `skill list` 버전·수정 상태, Cloud Build 사전 검증, Unity 7.0 Editor JSON, 프록시·Doctor·CI 동작을 반영했다. 실제 사용자 Windows CLI·Editor 연동 검증을 수행한 것은 아니다.

- 2026-12-10에 [Codex CLI 0.175.0 공식 릴리스](https://github.com/openai/codex/releases/tag/rust-v0.175.0)와 관련 PR을 기준으로 제거된 Cloud/Apply 명령, `-c`/`--config` 레거시 키 제한, `exec --cloud` 비대화형 Cloud 실행, `/diff` 범위 확장, Plugin Hook 승인 규칙을 3.3절에 반영했다. 실제 Windows Codex CLI 실행·Cloud 계정·Unity Editor 검증을 완료했다는 의미는 아니다.

- 2026-12-11에 OpenAI Codex CLI 0.176.0·0.177.0 공식 릴리스 노트에 따라 **사용자 직접 승인 기본값, 명시적 `approvals_reviewer`, `exec --json` 메시지 단계·하위 에이전트 이벤트, 조건부 `config_tools`, Cloud `/plugins`, Hook/Sandbox 보호, 관리형 OpenTelemetry Gateway 및 프로젝트 지침 로딩 변경**을 3.4절에 반영했다. 자동화 스크립트·config.toml 설정·실제 Codex 설치본을 변경하거나 Windows/Unity 실행 테스트를 수행한 것은 아니다.

검토 기준 버전은 문서 작성 당시의 명령어 검증 이력이며, 실제 작업 시 사용할 CLI 버전을 고정하거나 자동 업데이트를 제한하지 않는다.

Unity CLI의 명령어와 옵션은 버전 업데이트에 따라 변경될 수 있다.

실제 명령 실행 전에는 설치된 Unity CLI의 `--help` 출력을 우선 확인하고, 공식 명령어 레퍼런스와 릴리스 노트를 참고한다.

특히 기존 명령어가 제거되거나 이름이 변경된 경우 공식 릴리스 노트의 변경 사항을 확인하여 이 문서를 갱신한다.

**공식 참고 문서**

- [Unity CLI 공식 릴리스 노트](https://docs.unity.com/en-us/unity-cli/release-notes)
- [Unity CLI 공식 명령어 레퍼런스](https://docs.unity.com/en-us/unity-cli/reference)
- [Unity CLI 공식 안내: 설치와 기본 명령](https://github.com/Unity-Technologies/skills/blob/main/skills/unity-cli/SKILL.md)
- [CLI 자체 업데이트](https://github.com/Unity-Technologies/skills/blob/main/skills/unity-cli/references/diagnostics-maintenance.md)
- [MCP 등록과 Pipeline 관리](https://github.com/Unity-Technologies/skills/blob/main/skills/unity-cli/references/integration-advanced.md)
- [Codex MCP 설정과 재시작](https://developers.openai.com/codex/mcp/)

**버전 변경 시 확인 원칙**

1. `unity --version`으로 현재 설치 버전을 확인한다.
2. 공식 릴리스 노트에서 명령어 추가·변경·삭제 여부를 확인한다.
3. `unity --help` 및 해당 하위 명령의 `--help`로 실제 지원 여부를 확인한다.
4. 변경된 명령어가 있다면 이 문서의 해당 절을 수정한다.
5. 확인일과 검토 기준 버전을 갱신한다.
6. 지원 여부가 확인되지 않은 명령어를 임의로 추측하여 사용하지 않는다.

이 문서는 실행 지침이며, 작성 시 사용자 PC의 설치 상태를 직접 점검하거나 업데이트한 결과 보고서는 아니다.
