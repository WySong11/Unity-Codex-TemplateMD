# Unity CLI Stable 업데이트 점검 및 설치 (Windows)

**Unity CLI**는 Unity Editor, Unity Hub, Codex CLI와 별개입니다. 이 스크립트는 **설치된 Unity CLI만** 확인하고, 사용자가 명시적으로 선택하면 Unity CLI의 **최신 Stable 채널**로 업데이트합니다.

## 파일

| 파일 | 역할 |
|---|---|
| `UnityCLIUpdate.bat` | Windows 더블클릭/명령줄 진입점 |
| `UnityCLIUpdate.ps1` | 버전 확인, 공식 Stable 업데이트 명령, 결과 재검증 |
| `UnityCLIUpdate_README.md` | 사용 설명서 |

**BAT와 PS1을 같은 `Batch` 디렉터리에 두세요.** BAT는 CRLF, PS1/MD는 LF로 작성했습니다.

## 실행

```bat
REM 기본: 최신 Stable 존재 여부만 조회 (읽기 전용)
Batch\UnityCLIUpdate.bat

REM 명령줄에서 명시적 점검
Batch\UnityCLIUpdate.bat -Action Check

REM 사용자가 선택하여 실제 CLI 업데이트 (Y 또는 yes 확인)
Batch\UnityCLIUpdate.bat -Action Update
```

진행 전에 Unity CLI에 의존하는 자동화 작업을 마치고, 필요하면 터미널 또는 Codex 세션을 새로 시작하여 결과를 확인하세요. 별도의 Codex 세션 종료/재시작을 강제로 수행하지 않습니다.

## Check: 설치 전 점검

1. `Get-Command unity -All`로 실제 PATH 후보를 조사합니다. 여러 위치에서 다른 실행 파일이 발견되면 잘못된 실행 파일을 변경하지 않기 위해 중단합니다.
2. `unity version --format json`으로 **현재 버전과 채널**을 확인합니다.
3. `unity self-update --check --channel stable --format json`으로 **공식 최신 Stable 후보**를 확인합니다. CLI의 JSON `success` 및 `data`를 검사합니다.
4. 최신 Stable과 비교하여 **최신/업데이트 필요/확인 불가/더 높은 버전**을 구별합니다.
5. Check 동작에는 설치, 설정 파일 변경, 자동 갱신, Unity Editor 빌드, Git 커밋·푸시가 없습니다.

네트워크, 버전 조회, CLI 호환성 문제가 있으면 추정하지 않고 실패로 보고합니다.

## Update: 사용자가 명시적으로 승인한 경우만

1. Check를 먼저 수행합니다.
2. 최신 Stable이 더 새 버전인 경우 **Y/yes** 입력을 받고 나머지 입력은 취소합니다.
3. 직전에 다시 조회하여 설치 버전이나 최신 후보가 변경되지 않았음을 확인합니다.
4. 공식 명령 `unity self-update --channel stable --yes --format json`을 실행합니다. 임의 설치 스크립트를 내려받아 실행하지 않습니다.
5. 설치 결과의 `installedVersion`, `latestVersion`, `appliesAfterExit`와 재조회된 실제 버전을 확인합니다.
6. Windows에서 업데이트 파일 교체가 **프로세스 종료 후 적용**될 수 있습니다. 이때 성공을 확정하지 않고 `5`(검증 대기)를 반환하며, 새 터미널에서 Check를 다시 실행하도록 안내합니다.

최신 Stable보다 현재 설치 버전의 핵심 버전이 높은 경우 **다운그레이드를 자동 수행하지 않습니다**. 프리릴리스에서 Stable로 이동하더라도 하향 버전 변경은 사용자에게 별도로 결정받아야 합니다. 설치 방식에 따라 Unity Hub/MSIX 등에서 실제 반영 시간이 다를 수 있습니다.

**주의:** 기존 프로젝트에 설치된 `com.unity.pipeline`이나 Unity Skill/Plugin/MCP 구성, Unity Editor, Unity Hub, Codex CLI는 이 도구로 업데이트하지 않습니다. 필요한 경우 `UnityCodexSetup.bat` 및 `MD/UNITY_TOOLING.md` 지침으로 별도 관리합니다.

## 종료 코드

| 코드 | 의미 |
|---|---|
| `0` | 이미 최신 Stable이거나 업데이트 후 새 Stable 버전을 검증함 |
| `2` | Check에서 최신 Stable 업데이트가 확인됨 (정상적인 진단 결과) |
| `4` | 승인 취소, 중복 설치 경로, 자동 다운그레이드 제한 또는 확인 상태 변화로 업데이트 중단 |
| `5` | 업데이터는 성공했으나 실제 CLI 버전은 다음 프로세스/터미널에서 재검증 필요 |
| `1` | CLI 누락, 명령 미지원, JSON/네트워크/업데이트/기타 실패 |

## 공식 문서

- [Unity CLI 설치 및 업데이트](https://docs.unity.com/en-us/unity-cli/use-unity-cli)
- [Unity CLI 구성·진단·유지보수](https://docs.unity.com/en-us/unity-cli/reference/cli-config-diagnostics-commands)
- [Unity CLI 공식 명령 참조 Skill](https://github.com/Unity-Technologies/skills/blob/main/skills/unity-cli/references/diagnostics-maintenance.md)
- [기존 템플릿 도구 관리 규칙](../MD/UNITY_TOOLING.md)

**검증 범위:** GitHub 업로드 파일과 호출 경로·분기·명령 인수의 정적 검증을 수행했습니다. Windows에서 설치된 Unity CLI를 사용한 실제 업데이트/재시작 통합 테스트는 수행하지 않았습니다.
