# Codex PowerShell Sandbox 테스트 (Windows)

이 도구는 **Codex의 셸에서 PowerShell 명령을 실행할 수 있는지** 확인하기 위한 진단용입니다. 이전에 파일 편집 도구로는 성공했지만 PowerShell 셸 초기화에는 실패한 상황을 구분하는 데 사용합니다.

## 구성 파일

- `CodexSandboxTest.bat`: Windows CMD 진입점. PowerShell을 실행하고 종료 코드를 보고합니다.
- `CodexSandboxTest.ps1`: 지정한 Workspace 폴더에서 파일을 **생성 → 읽기/내용 검증 → 삭제/잔여 파일 검증**합니다.

**BAT와 PS1은 반드시 같은 디렉터리**에 배치하세요. 관리자 권한 상승, 승인 요청, 샌드박스 설정 변경, PowerShell 실행 정책 우회, 다른 파일 편집 도구로의 자동 우회는 수행하지 않습니다.

## 사용 방법

Codex의 셸 도구가 실행 가능한 상태에서 다음과 같이 **Codex를 통해 명령을 실행**하십시오.

```bat
REM Codex 셸의 현재 작업 폴더를 테스트 (BAT/PS1의 전체 경로로 실행)
"D:\path\to\Unity-Codex-TemplateMD\Batch\CodexSandboxTest.bat"

REM 정확히 TennisDraw Workspace를 지정해 테스트
"D:\path\to\Unity-Codex-TemplateMD\Batch\CodexSandboxTest.bat" "D:\Dev\GitHub\Unity_Class\TennisDraw"
```

`D:\path\to`는 실제 TemplateMD 저장소 위치로 바꾸세요. **인수를 생략하면 BAT를 실행한 명령 프롬프트의 현재 폴더(`%CD%`)가 대상**입니다. BAT가 위치한 저장소의 `Batch` 폴더를 자동으로 Workspace라고 판단하지 않습니다.

Codex에 다음처럼 요청할 수도 있습니다.

> 현재 Workspace에서 `CodexSandboxTest.bat`를 **Codex의 셸 실행 도구로** 실행해 주세요. 권한 상승이나 추가 승인 요청은 하지 마세요. PowerShell 초기화가 실패하면 파일 편집 도구로 우회하지 말고 출력된 오류를 보고해 주세요. 테스트 대상 Workspace는 `D:\Dev\GitHub\Unity_Class\TennisDraw`입니다.

## 예상 작업과 안전 동작

1. `powershell.exe -NoLogo -NoProfile -NonInteractive`를 사용합니다. PowerShell 실행 정책은 변경하거나 우회하지 않습니다.
2. 확인된 Workspace의 `CodexShellTest.tmp` 파일이 이미 존재하면 **덮어쓰거나 삭제하지 않고 실패**로 종료합니다.
3. 없는 경우 PowerShell `New-Item`, `Set-Content`, `Get-Content`, `Remove-Item`으로 테스트합니다.
4. 파일 내용을 비교하고 실제 삭제 여부를 확인합니다. 중간 단계가 실패해도 **본 실행에서 직접 생성한 파일만** 정리하려고 시도합니다.
5. 실제 PowerShell 버전, 호출 당시 현재 디렉터리, 테스트 파일 경로, 성공/실패, 오류 종류·식별자·위치를 출력합니다.

## 종료 코드

| 코드 | 의미 |
|---|---|
| `0` | PowerShell 파일 생성·읽기·삭제 및 삭제 후 부재 확인 성공 |
| `1` | PowerShell 실행 또는 파일 테스트 실패. 오류 내용 확인 필요 |
| `2` | BAT 인수가 잘못됨 (도움말 출력 포함) |

## 중요한 진단상의 한계

**탐색기에서 BAT를 더블클릭해 성공하더라도 Codex Sandbox가 정상이라는 의미는 아닙니다.** 외부 CMD/PowerShell은 Codex 도구의 제한이나 승인 동작을 그대로 재현하지 않습니다. Codex **내부의 셸 실행 도구를 통해 BAT를 실행**해야 해당 실행 문맥의 제한을 확인할 수 있습니다.

이 테스트 자체는 별도의 권한 상승이나 승인 창을 요청하지 않습니다. 그러나 Codex가 해당 셸 호출에 대해 **실행 전에 승인을 요구하는지 여부는 BAT가 제어할 수 없습니다**. 그 경우 승인 요청을 거절하고 승인 없이 실행할 수 없었다고 보고하세요. 또한 Codex 셸 초기화가 BAT 실행 전 실패했다면 BAT/PS1의 코드 자체는 실행되지 않아 원인을 세부적으로 분석할 수 없습니다. Codex 도구가 반환하는 오류 메시지로 진단해야 합니다.

설정 파일의 `sandbox_mode`, `approval_policy` 및 현재 세션의 실제 적용 정책은 다를 수 있습니다. 테스트 성공은 **현재 호출 문맥에서의 파일 쓰기 접근만** 확인할 뿐, 권한 정책 전체의 정상 작동을 보증하지 않습니다.

**테스트 상태:** 코드 구조와 검사/정리 분기를 정적으로 검토했습니다. 실제 Windows 11 + Codex Sandbox 통합 실행은 수행하지 않았습니다.
