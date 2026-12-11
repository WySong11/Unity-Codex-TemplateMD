# Windows 개발 환경 설정과 점검

이 안내서는 Windows 11에서 **Git · Codex CLI · Unity CLI · Unity Editor**를 사용하는 개발 환경을 점검하기 위한 것이다. 실제 설치·업데이트를 강제하지 않으며 사용자가 선택한 설치 방식·버전 고정·조직 정책을 우선한다.

## 1. 각 도구의 역할 구분

| 도구 | 하는 일 | 상태 확인 예 |
|---|---|---|
| Git | 소스 버전 관리 | `git --version` |
| Codex CLI | 로컬 Codex CLI 작업·자동화 | `codex --version` |
| Codex 앱·IDE 확장 | GUI/편집기 통합 | 앱 또는 확장 자체 설정에서 확인 |
| Unity CLI | Unity 서비스·Editor·Pipeline 관련 명령 | `unity --version` |
| Unity Hub / Editor | 실제 프로젝트 편집·컴파일·빌드 | Hub 및 프로젝트 `ProjectVersion.txt`에서 확인 |
| Unity MCP / Pipeline | Codex와 Unity Editor의 도구 호출 연결 | 별도 상태 조회·실제 연결 검증 필요 |

**Codex CLI 업데이트와 Unity CLI 업데이트는 서로 별개**다. Unity Hub·Editor 설치 여부도 CLI 설치 여부로 단정하지 않는다.

## 2. 사전 점검: 읽기 전용 PowerShell

프로젝트 또는 저장소의 내용을 변경하지 않는 명령부터 실행한다.

```powershell
Get-Location
git --version
Get-Command codex -All -ErrorAction SilentlyContinue
Get-Command unity -All -ErrorAction SilentlyContinue
codex --version
unity --version
```

설치되지 않은 명령은 실패하거나 실행 파일이 조회되지 않을 수 있다. 실패를 설치 완료 또는 최신 버전으로 간주하지 않는다. `Get-Command` 결과가 여러 개인 경우 현재 PowerShell에서 실제 호출되는 실행 파일을 확인한다. PowerShell·CMD·VS Code·WSL은 PATH와 설정 위치가 다를 수 있다.

## 3. Git 설치 및 저장소 가져오기

- Git이 없다면 [Git for Windows 공식 다운로드](https://git-scm.com/downloads/win)에서 설치 안내를 확인한다.
- 기존 Git 작업 디렉터리가 있으면 사용자 변경을 보존한다. 새로 가져올 경우 GitHub에서 직접 Clone 또는 **Code → Download ZIP**을 선택한다.
- Clone의 경우 아래는 **예시**이며, 실제 다운로드 위치는 사용자가 지정한다.

```powershell
git clone https://github.com/WySong11/Unity-Codex-TemplateMD.git
cd Unity-Codex-TemplateMD
```

ZIP으로 가져온 폴더는 Git 커밋 이력을 포함하지 않는다. 관련 문서를 읽는 데는 문제없지만 Git 작업 과정은 달라질 수 있다.

## 4. Codex CLI 확인 및 유지보수

1. `codex --version`과 `Get-Command codex -All`로 설치본을 확인한다.
2. 설치·업데이트 방법과 안정 버전은 [Codex CLI 공식 릴리스](https://github.com/openai/codex/releases/latest) 및 [Codex CLI 설치 안내](https://github.com/openai/codex)를 참고한다.
3. 기존 `Batch/CodexCLIUpdate.bat`에서 먼저 **버전 확인**을 선택한다. 직접 인수를 사용한다면 `-Action Check`를 사용한다.
4. 업데이트는 **실행 중인 Codex 세션을 안전하게 종료한 후 별도 터미널에서** 사용자 승인을 받고 진행한다. Codex가 현재 실행 중인 자기 세션을 자동 업데이트·강제 종료하지 않는다.

자세한 안전 동작은 [Codex CLI 업데이트 도구 안내](../Batch/CodexCLIUpdate_README.md)와 [Codex 운영 규칙](../MD/CODEX_TOOLING.md)을 따른다.

## 5. 기존 Codex config.toml 적용 전 확인

저장소의 [`.codex/config.toml`](../.codex/config.toml)은 바로 모든 PC에 적용할 범용 파일이 **아니다**. Windows 사용자 경로, 설치된 앱 버전·Plugin 경로·신뢰 프로젝트 경로가 포함될 수 있다.

- 현재 사용자 설정: 일반적으로 `%USERPROFILE%\.codex\config.toml`, `CODEX_HOME`을 사용하는 경우 해당 위치.
- 원본은 반드시 실제 PC 환경과 비교한다. 비밀정보나 사용자별 경로를 공개 저장소에 추가하지 않는다.
- [CodexDefaultConfig.bat 설명서](../Batch/CodexDefaultConfig_README.md)에 따르면 내용이 다를 때 사용자 확인 후 기존 파일을 백업한다. 실행하지 않았다면 **적용 완료로 보고하지 않는다**.
- 설정을 복사해도 Codex 앱·확장·CLI의 실제 실행 환경이 동일한지 별도로 확인한다.

**이 자료실 추가 작업에서는 기존 설정 파일을 수정하거나 복사하지 않는다.**

## 6. Unity CLI 및 Unity Editor 확인

1. [Unity CLI 공식 문서](https://docs.unity.com/en-us/unity-cli/use-unity-cli) 및 [릴리스 노트](https://docs.unity.com/en-us/unity-cli/release-notes)를 확인한다.
2. `unity --version`으로 CLI를 확인한 뒤 [Unity CLI 업데이트 도구](../Batch/UnityCLIUpdate_README.md)에서 **Check** 기능부터 사용한다.
3. 지원 버전에서는 `unity preflight`로 계정·조직·라이선스·설치 Editor·약관 상태를 조회할 수 있다. **조회 성공을 인증·라이선스 정상으로 오인하지 않는다.** 출력에는 계정 정보가 포함될 수 있으니 공유를 주의한다.
4. Unity Hub와 Editor는 CLI와 별도로 설치·관리한다. 프로젝트의 Unity 버전은 `ProjectSettings/ProjectVersion.txt`로 확인한다.
5. Unity MCP·Pipeline·Skill 설치 및 연결은 별도 승인·호환성 확인이 필요하다. [Unity 통합 설정 가이드](../Batch/UnityCodexSetup_README.md)와 [Unity 도구 규칙](../MD/UNITY_TOOLING.md)을 따른다.

```powershell
# 지원하는 Unity CLI에서만 사용
unity preflight
# 실제 Unity 프로젝트 루트의 ProjectVersion.txt 확인
Get-Content .\ProjectSettings\ProjectVersion.txt
```

마지막 명령은 **Unity 프로젝트 루트**에서만 사용한다. 이 자료실 저장소 자체에는 `Assets/`·`Packages/`·`ProjectSettings/`가 없을 수 있으므로 대상 경로를 혼동하지 않는다.

## 7. 환경 진단과 오류 복구

- Codex 셸·PowerShell Sandbox 문제는 [Codex Sandbox 진단 도구 안내](../Batch/CodexSandboxTest_README.md)에서 실제 호출 문맥을 확인한다. 진단 도구는 테스트 대상 Workspace에 임시 파일을 생성·삭제할 수 있으므로 **완전한 읽기 전용 검사가 아니다**.
- Unity CLI 인증 만료는 [UnityAuthRepair 안내](../Batch/UnityAuthRepair_README.md)의 `-Action Check`로 먼저 구분한다. 계정 전환·로그인은 명시적으로 승인받는다.
- 설치 상태, 실제 실행 상태, Editor 연결, 컴파일·테스트 성공은 각각 다른 판정이다. 수행하지 않은 작업을 성공으로 기록하지 않는다.
