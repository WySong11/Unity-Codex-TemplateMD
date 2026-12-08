# Codex CLI Stable 업데이트 점검·선택적 설치 (Windows)

Codex CLI는 Unity CLI와 **별도 프로그램**입니다. 실행 중인 Codex를 업데이트하면 현재 세션이 중단되거나 실행 파일 잠금 문제가 발생할 수 있으므로, **조회와 설치를 분리**합니다.

## 파일

| 파일 | 용도 |
|---|---|
| `CodexCLIUpdate.bat` | **더블클릭 시 1/2/3 선택 메뉴**, 명령줄 인수 지정 시 기존 자동화용 직접 실행 |
| `CodexCLIUpdate.ps1` | 설치된 CLI와 OpenAI의 GitHub 최신 Stable을 비교하고, 명시적 요청 시 공식 `codex update` 실행 |
| `CodexCLIUpdate_README.md` | 실행법, 종료 코드 및 안전 기준 |

BAT와 PS1은 **같은 폴더**에 둡니다. BAT은 UTF-8 without BOM + CRLF, PS1/MD는 UTF-8 without BOM + LF로 작성했습니다. 콘솔 메시지는 영문으로 유지합니다.

## 사용 방법

```bat
REM 가장 쉬운 방법: 파일 더블클릭 (대화형 1/2/3 메뉴)
Batch\CodexCLIUpdate.bat

REM 새 Stable 출시 여부만 조회
Batch\CodexCLIUpdate.bat -Action Check

REM Codex 작업을 끝내고 모든 세션을 종료한 뒤, 별도 PowerShell에서 실행
Batch\CodexCLIUpdate.bat -Action Update
```

### 더블클릭 메뉴 (인수를 주지 않고 실행)

```text
==================================================
   Codex CLI Stable Maintenance
==================================================
  [1] Check installed / latest Stable version
  [2] Update Codex CLI (requires confirmation)
  [3] Exit
==================================================
Select [1/2/3]:
```

- **1번 확인:** 기존 `-Action Check`와 동일한 **읽기 전용** 조회만 수행합니다. 업데이트가 발견되면 내부 종료 코드 `2`를 반환하지만 설치하지 않습니다.
- **2번 업데이트:** 기존 `-Action Update`를 실행합니다. 설치 경로·실행 중인 Codex 프로세스·공식 `codex update` 지원 여부를 검사하고, **PowerShell의 별도 `y/yes` 확인을 통과한 경우에만** 설치를 시도합니다. 다른 입력은 취소입니다.
- **3번 종료:** 마지막 실행 작업의 종료 코드를 유지하며 배치를 종료합니다. 메뉴에서 아무 작업도 실행하지 않았다면 `0`입니다.
- 1번 또는 2번 작업이 끝나면 종료 코드가 표시됩니다. 키를 눌러 메뉴로 돌아가 다른 작업을 선택할 수 있습니다.
- **명령줄 직접 실행은 호환 유지:** `CodexCLIUpdate.bat -Action Check` 또는 `-Action Update`로 실행하면 **메뉴나 일시정지 없이** 기존 PowerShell 로직의 종료 코드를 그대로 전달합니다. 스크립트/CI에서는 명령줄 모드를 사용하세요.

**중요:** Codex CLI를 실행 중인 터미널이나 Codex 세션 안에서 2번을 선택하는 것은 권장하지 않습니다. 세션을 저장·종료하고 **독립된 Windows 터미널 또는 탐색기에서** 업데이트를 실행하세요.

### Check

- `codex --version`과 `Get-Command codex -All`에 해당하는 PATH 후보를 조회합니다.
- OpenAI 공식 `openai/codex` GitHub의 **`releases/latest`** API에서 최신 정식 릴리스를 조회합니다. Alpha/Beta는 대상에서 제외하며, 실패하거나 새 태그 형식을 이해하지 못하면 최신이라고 가정하지 않습니다.
- 결과만 출력합니다. **설치, Codex 종료·재실행, 설정 변경, Git 작업을 하지 않습니다.**
- 여러 번의 반복적인 네트워크 조회를 자동 수행하지 않습니다. 사용자가 Check를 실행할 때만 조회합니다.

### Update

1. 위와 같은 현재/최신 버전 조회를 먼저 수행합니다.
2. 설치 경로가 여러 곳이면 중단하여 잘못된 Codex CLI를 업데이트하지 않도록 합니다. 같은 폴더의 npm 명령 shim(`.ps1`·`.cmd`)은 한 설치로 취급합니다.
3. Windows의 실행 중인 `codex.exe` 프로세스가 확인되면 중단합니다. **Codex 채팅 내부에서 이 BAT를 실행해 자기 자신을 업데이트하는 용도로 사용하지 마세요.**
4. 실제 업데이트 대상이 있을 때 사용자에게 `y` 또는 `yes` 동의를 요청합니다. 다른 입력은 취소입니다.
5. 설치본이 지원하는 경우 **공식 `codex update`**를 실행합니다. 설치 프로그램의 추가 프롬프트가 있을 수 있습니다.
6. 완료 후 같은 실행 환경에서 `codex --version`을 다시 확인합니다. 변경이 아직 보이지 않으면 새 터미널에서 재검증하도록 안내합니다.

**중요:** `codex update`를 지원하지 않는 설치본은 자동 재설치·다른 패키지 관리자 전환을 하지 않고 공식 설치 문서를 안내합니다. Windows Store의 Codex 데스크톱 앱, VS Code 확장, Unity CLI, Unity Editor와 Unity Plugin은 업데이트 대상이 아닙니다. 앱/확장이 내장하는 별도 Codex 런타임은 CLI PATH의 설치본과 다를 수 있습니다.

## 종료 코드

| 종료 코드 | 의미 |
|---|---|
| `0` | 최신 Stable이거나 업데이트 후 버전 검증 성공 (이미 Stable보다 높은 설치 버전이면 다운그레이드 없이 보고) |
| `2` | Check에서 새로운 Stable이 발견됨 (정상적인 진단 결과) |
| `4` | Update 보류: 실행 중인 세션, 중복 설치 경로, 업데이트 미지원 또는 사용자 취소 |
| `5` | 업데이터 성공 응답이지만 현재 PATH의 새 버전은 아직 검증되지 않음 |
| `1` | 버전·GitHub API 조회/파싱 오류, 설치 실패 또는 예상하지 못한 오류 |

Check는 인터넷/공식 GitHub API에 접근할 수 있어야 합니다. API 요청이 막히거나 레이트 리밋이 발생하면 **확인 불가**로 보고하고 설치를 중단합니다. `Get-Process`는 로컬에서 관측할 수 있는 프로세스만 확인하므로 다른 사용자/원격 세션까지 완전하게 검사한다는 뜻은 아닙니다.

## 세션 재시작과 복원

- 현재 개발 작업을 저장·Commit할 필요가 있다면 기존 정책에 따라 마친 후, 직접 `codex`를 종료합니다.
- 별도의 터미널에서 `-Action Update`로 업데이트하고 새 PowerShell에서 `codex --version`을 재확인합니다.
- 새 세션을 시작할 때 `codex`를 사용합니다. 이전 대화를 이어야 하면 `codex resume`을 **직접 선택**하되 진행 중 명령·미저장 버퍼·외부 도구 연결 상태까지 완전하게 복원된다고 가정하지 않습니다.
- Codex의 기본 업데이트 배너(`check_for_update_on_startup`)는 **알림 기능**으로 유지하고 본 BAT가 백그라운드 자동 업그레이드나 Codex 자동 재시작을 수행하지 않도록 합니다.

## 참고

- [Codex CLI 명령어: update](https://learn.chatgpt.com/docs/cli/reference)
- [공식 Codex 코드 저장소/설치](https://github.com/openai/codex)
- [공식 Codex Stable 릴리스](https://github.com/openai/codex/releases/latest)
- [도구 관리 공통 정책](../MD/UNITY_TOOLING.md)

**검증 상태:** GitHub에서 메뉴의 분기·명령줄 인수 전달·종료 코드·파일 형식을 정적 확인했습니다. 실제 Windows CMD/PowerShell의 메뉴 입력과 Codex 설치 업데이트/프로세스 충돌은 아직 실행 검증하지 못했습니다. 업데이트 전에는 Check로 조회하고 실행 파일 경로를 확인하세요.
