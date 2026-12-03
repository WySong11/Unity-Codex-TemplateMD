# Unity CLI 로그인 만료 진단·복구

`UnityAuthRepair.bat`은 Windows에서 Unity CLI 1.2.0의 세션 만료/로그아웃 문제를 처리하는 도구입니다. **계정 목록에 저장되어 있어도 CLI 세션이 만료되어 있을 수 있습니다.**

## 파일 구성

| 파일 | 역할 |
|---|---|
| `UnityAuthRepair.bat` | 더블클릭·명령줄 실행기 (Windows PowerShell 5.1 호출) |
| `UnityAuthRepair.ps1` | JSON 인증 상태 판별, 명시적 계정 전환 및 브라우저 로그인 |
| `UnityAuthRepair_README.md` | 사용법과 안전 정책 |

**BAT과 PS1은 같은 폴더에 두세요.** BAT은 UTF-8 without BOM + CRLF, PS1/MD는 UTF-8 without BOM + LF로 저장합니다. 실행 메시지는 영문으로 작성했습니다.

## 더블클릭으로 복구

1. `UnityAuthRepair.bat`을 더블클릭합니다.
2. `unity auth status --format json`의 종료 코드와 JSON `success`·`errors`를 확인합니다.
3. `NOT_SIGNED_IN` 또는 `SESSION_EXPIRED`면 `unity auth accounts`로 저장된 계정을 보여줍니다.
4. 저장된 계정 전환을 시도하려면 해당 **계정 이름**을 입력하고, 건너뛰려면 Enter를 누릅니다.
5. 인증이 복구되지 않았으면 브라우저 로그인 사용을 묻습니다. **`y`를 입력할 때만** `unity auth login`을 실행합니다.
6. 최종 `unity auth status` 및 읽기 전용 `unity preflight` 결과를 표시합니다.

이미 로그인 상태라면 계정 전환·재로그인을 하지 않습니다. 계정 비밀번호나 토큰을 직접 입력받거나 저장하지 않습니다.

## 명령줄 사용

```bat
REM 대화식 점검 및 필요시 복구 (기본)
Batch\UnityAuthRepair.bat

REM 읽기 전용 진단. 전환/로그인/Editor 실행 없음
Batch\UnityAuthRepair.bat -Action Check

REM 복구 성공 후에만 명시된 Unity 프로젝트 실행
Batch\UnityAuthRepair.bat -Action Repair -ProjectPath "D:\Dev\GitHub\Unity_Class\TennisDraw" -OpenProject
```

`-OpenProject`는 `-ProjectPath`가 지정됐을 때만 허용합니다. 실제 Unity 프로젝트 루트를 검사한 후 그 폴더에서 `unity open`을 실행합니다. 반환 코드 0은 **Editor 로딩 완료의 증거가 아니므로** 실제 Editor를 확인하세요.

## 종료 코드와 예외

| 코드 | 의미 |
|---|---|
| `0` | CLI 로그인 상태 확인 성공 |
| `3` | 로그인 필요 또는 사용자가 복구 진행을 취소함 |
| `1` | CLI/인증 검증 실패 또는 요청한 프로젝트 실행 실패 |

`preflight`의 종료 코드 0은 각 섹션을 읽었다는 뜻이지 모든 설정이 준비됐다는 뜻이 아닙니다. CLI 상태 자체를 `auth status`의 JSON과 종료 코드로 별도 검증합니다. 단순 인증 만료가 아닌 네트워크·인증 브로커 오류는 자동 로그인으로 오인하지 않습니다.

## 안전 원칙 및 제한

- 저장된 계정을 자동으로 전환하지 않으며 `unity auth logout`, 계정 제거, 인증 정보 삭제, 라이선스 변경, Editor/CLI 업데이트, Git 명령을 실행하지 않습니다.
- `-Action Check`는 읽기 전용입니다. `-OpenProject`와 함께 사용할 수 없습니다.
- Unity 인증 브로커에 대한 로그인은 공식 `unity auth login`으로만 수행합니다.
- `preflight` 출력에는 계정·조직·라이선스 정보가 포함될 수 있으니 공유 전에 확인하세요.
- **실제 Windows PowerShell 5.1 및 Unity CLI 1.2.0에서 실행 테스트를 완료한 것은 아닙니다.** 먼저 `-Action Check`로 확인하세요.

공식 자료: [Unity CLI 로그인](https://docs.unity.com/en-us/unity-cli/use-unity-cli) · [통합 진단](https://docs.unity.com/en-us/unity-cli/reference/cli-config-diagnostics-commands) · [계정 명령](https://docs.unity.com/en-us/unity-cli/reference/accounts-licenses-cloud-commands)
