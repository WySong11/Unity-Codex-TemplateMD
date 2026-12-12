# Codex CLI · 설정 · 자동화 · 보안 도구 관리 규칙

이 문서는 **Codex CLI 자체의 현재 운영 정책**을 정의한다. [UNITY_TOOLING.md](UNITY_TOOLING.md)는 Unity CLI·MCP·Pipeline·Editor를, [BUILD.md](BUILD.md)는 실제 프로젝트 빌드·테스트를 담당한다. 문서를 읽거나 복사해도 도구 설치·업데이트, Hook 실행, 승인 및 외부 로그 전송이 자동 시작되지 않는다.

## 1. 목적과 적용 시점

- Codex CLI 자체의 업데이트, 설정·승인·Sandbox, 비대화형 자동화, Cloud, Plugin·MCP·Hook·관측 및 호환성 문제에 적용한다.
- **Unity 첫 구현 작업이라는 이유만으로 Codex 자체 버전 확인·업데이트를 반복하거나 Plugin을 설치하지 않는다.** Codex 점검은 새 Codex 세션 전 유지보수, 사용자 요청 또는 실제 오류·알림 발생 시에만 한다.
- 사용자 요청·조직 정책·실제 도구 권한을 우선한다. [AGENTS.md](../AGENTS.md)와 [READ.md](READ.md)는 읽는 시점을 안내하고, 파일 형식과 Git 처리는 [FILE.md](FILE.md)·[GIT.md](GIT.md)를 따른다.

## 2. Codex CLI 설치·업데이트

- Codex CLI는 **현재 작업을 수행 중인 에이전트 자체**이므로 Unity CLI/Pipeline 자동 최신화 대상이 **아니다**. 작업 중 `codex update`를 실행하거나 실행 중인 Codex 프로세스를 강제 종료·자동 재시작하지 않는다.
- Codex CLI 확인은 **새 Codex 세션 시작 전 유지보수 시점**, 사용자가 직접 요청한 경우, 또는 Codex CLI의 호환성 오류·업데이트 안내가 실제로 나타난 경우에만 수행한다. 기존 실행 중인 Unity 구현 작업마다 반복 조회하지 않는다.
- Codex 시작 시 업데이트 배너는 기본 Codex의 `check_for_update_on_startup` 기능으로 표시될 수 있다. **알림은 설치 완료나 즉시 업데이트 의무를 의미하지 않는다.** 설정 파일의 이 항목은 사용자 정책을 확인한 뒤 관리하며 이 템플릿이 자동으로 수정하지 않는다.
- Windows 전용 독립 도구 [`Batch/CodexCLIUpdate.bat`](../Batch/CodexCLIUpdate.bat) 및 [사용 설명서](../Batch/CodexCLIUpdate_README.md)를 제공한다. 인수 없는 실행은 메뉴이며 `-Action Check`는 읽기 전용, `-Action Update`는 모든 Codex 세션 종료 후 **별도 터미널에서 사용자 명시적 승인 하에만** 실행한다.
- 실제 Codex CLI는 `Get-Command codex -All`, `codex --version`으로 확인한다. 공식 GitHub `openai/codex`의 `releases/latest`를 최신 **Stable 후보**로 확인하며, 온라인 조회 실패나 불명확한 태그는 `확인 불가`로 보고한다. 프리릴리스·설치 경로 중복·버전 고정 및 조직 정책을 자동 변경하지 않는다.
- 설치 방식마다 업데이트 방법이 다를 수 있다. 확인된 설치본이 지원하는 `codex update`를 사용하며, 지원하지 않으면 **자동으로 npm/winget/Store/설치 스크립트로 갈아타지 않고** 공식 가이드와 실제 설치 방식에 따라 별도 조치한다. 사용자 PC의 VS Code 확장·Codex 데스크톱 앱·앱 번들 런타임은 CLI 업데이트와 구분한다.
- 업데이트 전 실행 중인 Codex 프로세스와 작업·미저장 상태를 확인하고, 완료 후 **새 PowerShell에서** `codex --version`을 재검증한다. 이전 대화는 사용자가 필요할 때 `codex resume`으로 다시 열 수 있지만 세션의 실행 중 작업이나 앱·MCP 연결이 동일하게 복원된다고 보장하지 않는다.
- 이 관리 규칙은 **Codex가 자신을 실행 중인 세션에서 업데이트·종료·재시작하라는 지시가 아니다.** 업데이트 알림이 발견되어도 현재 사용자 작업은 가능한 범위에서 마치고, 업데이트 보류 또는 확인 불가 상태를 보고한다.

Windows용 [CodexCLIUpdate.bat](../Batch/CodexCLIUpdate.bat)는 **더블클릭 시 1. 버전 확인 / 2. 업데이트 / 3. 종료 메뉴**를 표시한다. 자동화나 별도 PowerShell에서는 기존 명령줄 인수 방식과 종료 코드를 유지한다.

```powershell
# TemplateMD 루트에서 읽기 전용 조회
.\Batch\CodexCLIUpdate.bat -Action Check

# 실행 중인 Codex 세션을 모두 종료한 후 별도 터미널에서만
.\Batch\CodexCLIUpdate.bat -Action Update
```

## 3. 설정·승인·Sandbox

- 0.176.0부터 **승인 요청의 기본 처리 대상은 사용자 직접 검토**이다. 자동 검토를 계속 선택하려면 `approvals_reviewer` 설정을 명시적으로 확인한다. 현재 이 템플릿의 `.codex/config.toml`에는 `approval_policy = "on-request"` 및 `approvals_reviewer = "auto_review"`가 이미 명시되어 있으므로 **0.177.0 호환성만을 이유로 임의 변경하거나 삭제하지 않는다.**
- 자동 검토 설정이 존재한다는 사실만으로 현재 실행 중인 세션·IDE 확장·Cloud 환경에 동일하게 적용된다고 단정하지 않는다. 새로운 세션에서 `/status` 또는 `/debug-config` 등 설치본이 제공하는 실제 상태 확인 기능으로 **설정 계층, 실제 승인 담당 및 Sandbox 적용값**을 확인한다.
- 사용자 직접 승인·자동 검토·도구별 권한 및 조직 정책은 서로 다른 제어 계층이다. 자동 검토가 켜져 있어도 파괴적 변경, 다른 프로젝트 변경, 보안 우회, 사용자 승인 범위 밖의 작업을 자동 허용하지 않는다. `AGENTS.md`의 권한 규칙과 `GIT.md`의 Stage·Commit·Push 안전 기준을 유지한다.
- 0.176.0의 선택적 `config_tools` 기능은 활성화된 환경에서 **추론 강도·서브에이전트 제한**을 세션별로 수정하거나 기본값으로 저장할 수 있다. 실제 기능 활성화 여부를 확인하고, 모델 제안만으로 저장된 사용자 설정이나 권한을 변경하지 않는다. 아래 `-c` / `--config` 제한을 우회하는 용도로 간주하지 않는다.

- **`-c` / `--config` 제한:** 0.175.0부터 두 옵션은 **폐기 예정(deprecated)**이며 허용된 *레거시 설정 키*로만 제한된다. 허용되지 않은 키는 `--strict-config`를 사용하지 않아도 오류가 날 수 있다(일부 app-server 경로는 별도 처리). 새로운 설정이나 범용 TOML 덮어쓰기를 `-c KEY=VALUE`에 의존하지 않는다. 옵션으로 제공되는 값은 해당 전용 플래그를 사용하고, 지속 설정은 사용자/프로젝트의 `config.toml`을 **현재 내용·우선순위·적용 경로 확인 후** 변경한다. **대문자 `-C`(작업 디렉터리 지정)는 소문자 `-c`와 서로 다른 옵션**이다. 기존 `-c` 명령을 무조건 실패나 무조건 지원으로 판정하지 말고, 실제 허용 키와 종료 코드를 확인한다.

- 대문자 `-C`는 작업 디렉터리 지정이며 소문자 `-c`와 서로 다른 옵션이다. 허용된 설정 키는 실제 설치본 도움말로 확인한다.
- **모델 선택·제공업체 기능:** Codex의 *번들 모델 카탈로그 기본값*은 사용자/프로젝트의 명시적 `model` 설정과 다르다. 현재 템플릿은 `model = "gpt-6.2-sol"` 및 `model_reasoning_effort = "high"`를 명시하므로 신규 모델이 기본으로 추가됐다는 이유만으로 모델·추론 강도·승인·Sandbox 설정을 자동 전환하지 않는다. 실제 CLI 빌드·계정 권한·모델 목록·선택한 제공업체의 지원 기능을 확인한 뒤 사용자가 요청한 범위에서만 변경한다.
- **Bedrock·Vertex AI 모델 제약:** GPT-6.3 Astra는 번들 카탈로그에서 텍스트·이미지·오디오 입력을 표시할 수 있지만 Bedrock·Vertex AI에서는 **텍스트·이미지 입력만** 지원한다. 두 제공업체는 **Persistent 추론 옵션을 지원하지 않으며**, Vertex AI는 **Fast 속도 티어도 지원하지 않는다**. 모델의 이름만 보고 모달리티·추론·서비스 티어 호환성을 단정하거나 지원하지 않는 옵션을 강제하지 않는다.

## 4. 명령·Cloud 작업

- **삭제된 최상위 명령:** Codex CLI 0.175.0에서는 `codex cloud`와 `codex apply`를 제거했다. 기존 BAT·PowerShell·CI·Harness에서 두 명령(예: `codex cloud list`·`codex cloud exec`)을 호출하면 중단될 수 있다. 비대화형 **Cloud 작업 실행**은 `codex exec --cloud`로 이전하고, 과거 `codex apply`의 로컬 변경 적용을 다른 명령이 동일하게 지원한다고 추측하지 않는다. 적용 절차는 새 공식 도움말을 확인한다.
- **Cloud 작업의 선행조건:** `codex exec --cloud`는 저장된 ChatGPT 인증을 사용하며, `--cloud-env`로 Cloud 환경을 지정하거나 현재 GitHub origin에서 프로젝트를 추론할 수 있다. 기존 Cloud 스레드도 식별자(UUID)로 재개할 수 있으나, 정확한 인수와 지원 범위는 설치된 `codex exec --help`를 확인한다. `--json`은 JSONL 스트리밍에 사용한다. 입력·승인 요구 또는 완료 결과 복원 실패 시 비대화형 호출이 오류로 끝날 수 있으므로 **종료 코드와 이벤트 결과를 확인하고, 이미 제출된 작업을 무조건 다시 실행하지 않는다.**
- **로컬 Unity와 Cloud 구분:** Cloud 실행은 사용자 PC에서 실행 중인 Unity Editor에 자동으로 연결되지 않는다. `unity status`, `unity command` 및 로컬 컴파일·콘솔·EditMode/PlayMode 테스트를 Cloud 실행 결과만으로 통과 처리하지 않는다. 로컬 Unity의 검증·Git 전달은 이 문서와 `BUILD.md`·`GIT.md`를 유지한다.

- `/diff`의 전체 Worktree 확인이 Git 변경 소유권·Stage·Push 검증을 대체하지 않는다. Cloud에서 완료한 작업은 로컬 Unity Editor의 컴파일·테스트가 아니다.

## 5. JSONL·자동화 결과 판정

- `codex exec --json`의 JSONL 출력에 **메시지 진행 단계(message phases)** 및 **하위 에이전트 생성(subagent creation)** 이벤트가 추가됐다. 이전 이벤트 집합만 허용한 Harness·CI·PowerShell 파서는 신규 이벤트의 존재를 이유로 전체 실행을 무조건 실패시키지 않는다.
- JSONL은 **한 줄에 JSON 객체 하나**인 스트림으로 취급한다. 각 이벤트의 `type`·데이터 구조는 실제 설치본의 출력과 공식 문서를 기준으로 확인한다. 새 이벤트나 선택 필드가 나타나면 가능한 범위에서 안전하게 처리하며, 알 수 없는 이벤트는 민감정보를 제외해 기록하고 이후 검토 대상으로 분류한다. **모든 이벤트에 특정 필드가 있다고 가정하거나 출력 문자열만으로 파싱하지 않는다.**
- **작업 실행 성공**, **서브에이전트 생성**, **최종 답변 출력**, **Unity 컴파일/테스트 통과**는 서로 다른 상태다. 종료 코드와 명시적 작업 결과, 필요 시 `BUILD.md`에 따른 Unity 테스트를 각각 검증한다. 비대화형 승인·인증 실패나 Git 리뷰 대상 확인 실패(0.176.0의 `codex exec review` 종료 오류 포함)를 종료 코드와 오류 로그로 구분한다.
- 자동화 로그에는 인증 토큰, MCP 자격증명, 사용자 입력, 프로젝트 비밀정보 및 민감한 경로를 평문으로 수집하지 않는다. 로그 보관·공유·Git 추적은 기존 보안 정책에 따른다.

- 파서는 확장된 이벤트 종류를 수용하되, 미지의 이벤트를 성공이나 실패로 단정하지 않는다. 실제 종료 코드, 명시적 작업 결과, Unity 검증 리포트를 구별한다.

## 6. MCP·Plugin·Skill

- 0.177.0의 `/plugins`는 **Cloud에서 설치된 ChatGPT Plugin을 검색·자동완성하여 멘션**할 수 있는 기능이다. 터미널의 `codex plugin` 계열이나 Unity CLI의 `unity plugin` 계열과 구분한다. Cloud에 Plugin이 보이는 사실만으로 로컬 Windows/Unity Editor Plugin 설치, Skill 활성화, MCP 연결 또는 권한 승인까지 완료됐다고 판단하지 않는다.
- 0.176.0부터 HTTP·stdio discovery를 거부하는 일부 구형 MCP 서버 연결과 Windows의 깊은 저장소 경로에서 Plugin 설치를 개선했다. 실제 실패 증상이 있으면 `codex mcp list`, `codex plugin list`, 공식 진단 로그 및 해당 도구의 설치 상태를 확인한다. 문제 재현 없이 무조건 재등록·재설치하지 않는다.

- Cloud의 `/plugins`와 셸의 `codex plugin`, Unity CLI의 `unity plugin` 및 로컬 IDE 확장의 설치 상태는 서로 다르다. Unity Editor MCP 등록·연결은 [UNITY_TOOLING.md](UNITY_TOOLING.md)를 따른다.
- Plugin 검색·설치·활성화·권한 승인·호출 성공과 Skill 실제 인식은 각각 독립적으로 확인한다.

## 7. Hook·Worker·보안

- **TUI·Git·Plugin 개선:** `[tui]`의 `max_conversation_width = 100`은 선택적 화면 너비 제한이며 사용자 요청 없이 설정을 변경하지 않는다. `/diff`는 하위 폴더에서도 Worktree 전체의 Staged·Unstaged·Untracked 변경을 보여 주지만 **Stage 범위/변경 소유권/Push 안전 검증을 대체하지 않는다.** Agent Plugin의 `plugin.json` Hook 선언은 기존 Hook 승인 정책에 따르며 자동 권한 확대 또는 Hook 설치를 허용하지 않는다.

- 0.177.0에서 **Hook 제어 셸·패치 인수가 모델 메타데이터로 유출되는 문제**가 수정되고, Worker 재개 시 Workspace 메타데이터에 대한 Sandbox 보호가 유지되도록 개선됐다. Hook이 등록되었거나 Worker가 재개됐다는 사실을 권한 승격 또는 자동 테스트 성공으로 판단하지 않는다.

- **CLI 업데이트와 Hook 업데이트는 별도의 수명주기**다. CLI 버전이 변경됐다는 이유만으로 Hook Plugin을 재설치·재승인하거나 Hook 실행 범위를 확대하지 않는다. 사용 중인 Harness에서 실제 호환성을 검사한 후 필요한 경우에만 갱신한다.
- TemplateMD는 `MD/VALIDATION.md`, `Batch/Validate.ps1`, Hook 및 Manifest를 필수로 요구하지 않는다. 실제 프로젝트에 존재하고 해당 검증을 요청받았을 때만 적용한다.

## 8. 관측·로그·세션 복구

- **관리형 OpenTelemetry Gateway**를 통한 로그·메트릭·Trace 내보내기가 추가됐다. 기존 인증 활용은 실제 관리형 Gateway 및 조직 정책이 허용되는 경우에 한정된다. 수집 대상과 전송 범위, 자격증명·민감정보 처리, 보존 정책 및 비용을 확인하지 않고 이 템플릿의 `config.toml`에 exporter를 자동 추가하거나 활성화하지 않는다.

- 대화·사이드 채팅·Command Center 간 전환, Ctrl/Vim 입력 및 Worker 복구 안정성이 향상되더라도 **세션·MCP 연결·Unity Editor 검증 상태가 완전히 복원된다고 가정하지 않는다.** 필요한 경우 해당 프로젝트의 현재 상태만 읽기 전용으로 재확인한다.

- 0.177.0에서는 느린 환경의 **프로젝트 지침 로딩에 최대 5분**을 허용하도록 개선했다. 이는 모든 외부 Plugin/Unity MCP 연결이 5분 안에 성공한다는 보장이 아니며, 지침 로딩이 됐다는 사실만으로 Unity 작업 검증이 끝난 것이 아니다.

- 관리형 OpenTelemetry Gateway의 **인증·수집 대상·전송 범위·보존 정책·민감정보·비용**을 확인하지 않고 exporter를 활성화하지 않는다. 기존 `config.toml`은 사용자 요청 없이 변경하지 않는다.
- `[tui] max_conversation_width`는 선택적 화면 설정이다. 기존 화면 사용을 방해하지 않도록 사용자가 원할 때만 적용한다.

## 9. 호환성 기준·폐기 명령

실행 규칙은 위 기능별 절에서 관리하고, 이 표는 **최소 도입·변경 버전**만 표시한다. 새 버전마다 별도 절을 추가하지 않으며 버전별 상세는 [Codex CLI 명령어 HTML](../Codex_CLI_명령어_가이드.html)과 공식 릴리스에 남긴다.

| 기능 | 변경 기준 | 현재 정책 |
|---|---|---|
| Cloud 실행 및 `codex cloud`/`codex apply` 제거 | 0.175.0 | `codex exec --cloud` 사용; 로컬 패치 적용을 동일 기능이라 단정하지 않음 |
| `-c`/`--config` 제한 | 0.175.0 | 허용된 레거시 키만; 일반 설정은 전용 옵션·TOML 사용 |
| `/diff` 전체 Worktree·Plugin Hook 선언 | 0.175.0 | Git 안전 검사·Hook 승인 별도 유지 |
| 직접 승인 기본값과 명시적 `approvals_reviewer` | 0.176.0 | 기존 `auto_review` 명시 설정 유지 |
| `codex exec --json` 메시지 단계·서브에이전트 이벤트 | 0.176.0 | 확장 이벤트 파싱, 종료 코드·테스트 결과 구분 |
| 선택적 `config_tools`·구형 MCP·Windows 경로 개선 | 0.176.0 | 지원 확인 후 적용; 무단 설정 변경·재설치 금지 |
| Cloud `/plugins`·관리형 OpenTelemetry Gateway | 0.177.0 | Cloud 기능 구분·관측 기본 비활성 |
| Hook 메타데이터·Worker Sandbox·지침 로딩 개선 | 0.177.0 | 기존 보안 경계 유지, 오류 시 확인 |
| GPT-6.3 Astra 번들 기본 모델·Bedrock/Vertex 지원 | 0.177.3 | 명시적 `model` 설정 보존, 권한·지원 모달리티 확인 |
| Bedrock/Vertex Persistent 및 Vertex Fast 옵션 제한 | 0.177.3 | 지원하지 않는 제공업체 옵션 자동 필터링; 설정 강제 금지 |

**유지보수 원칙:** 실제 동작이 변경되면 **관련 기능 절만** 고친다. 폐기 명령·최소 지원 버전은 위 표에서 갱신한다. 단순 UI 개선·버그 수정은 실행 정책에 영향이 없으면 이 문서에 누적하지 않는다.

## 10. 읽기 전용 점검·공식 근거

```powershell
Get-Command codex -All
codex --version
codex --help
codex exec --help
codex mcp list
codex plugin list
codex features list
```

- [Codex CLI 공식 저장소](https://github.com/openai/codex) · [Stable 릴리스](https://github.com/openai/codex/releases/latest) · [0.177.3 모델·제공업체 변경](https://github.com/openai/codex/releases/tag/rust-v0.177.3)
- [명령어 HTML 및 버전별 변경 이력](../Codex_CLI_명령어_가이드.html)
- [Windows 업데이트 도구 사용 설명서](../Batch/CodexCLIUpdate_README.md) · [Unity CLI/Editor 관리](UNITY_TOOLING.md)

**검증 범위:** 문서 정리만으로 사용자 PC의 CLI 업데이트·Unity Editor 연결·Cloud 인증·Hook 실행 및 실제 테스트가 완료됐다고 보고하지 않는다.
