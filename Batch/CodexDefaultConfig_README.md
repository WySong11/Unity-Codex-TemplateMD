# Codex 기본 설정 설치 BAT (Windows 11)

`CodexDefaultConfig.bat`는 이 저장소의 [`.codex/config.toml`](../.codex/config.toml)을 **현재 Windows 사용자용 Codex 기본 설정**으로 복사합니다. **설치 과정에서 Codex CLI, 플러그인 또는 Unity CLI를 업데이트하지 않습니다.** 관리자 권한도 필요하지 않습니다.

## 설치 대상과 설정 우선순위

- **원본**: 저장소의 `.codex/config.toml`
- **대상**: `%USERPROFILE%\.codex\config.toml` (환경 변수 `CODEX_HOME`이 설정되어 있으면 `%CODEX_HOME%\config.toml`)
- **우선순위**: 사용자 기본 설정은 Codex 프로젝트의 `.codex/config.toml`, 명령줄 옵션 또는 선택한 프로필에 의해 덮어써질 수 있습니다. *프로젝트 설정을 전역 기본 설정으로 자동 등록하는 작업*은 아닙니다.

Codex CLI와 IDE 확장은 사용자 설정 파일을 공유할 수 있습니다. 앱별로 별도의 런타임/환경 변수를 사용하면 적용 대상이 달라질 수 있으므로 실제 `CODEX_HOME`을 확인하십시오.

## 설치 방법

### 방법 A. 전체 저장소 다운로드 (권장)

1. 저장소에서 **Code → Download ZIP**을 선택하여 압축을 풉니다. 기존 Git 체크아웃을 사용해도 됩니다.
2. `Batch/CodexDefaultConfig.bat`를 **더블클릭**하거나 명령 프롬프트에서 실행합니다.
3. 현재 사용 중인 `config.toml`이 다르면 **Y**를 눌러 백업 및 교체를 승인합니다. **N**을 누르면 변경하지 않습니다.
4. 완료 후 Codex CLI, VS Code Codex 확장, Codex 데스크톱 앱의 실행 중 세션을 종료하고 다시 실행하여 설정을 확인합니다.

### 방법 B. BAT 한 파일만 다운로드

`Batch/CodexDefaultConfig.bat`만 다운로드하여 실행하면, 로컬 저장소의 `.codex/config.toml`을 찾지 못할 때 **고정된 이 저장소의 `main` 브랜치**에서 `config.toml`을 HTTPS로 다운로드합니다. Windows 11 기본 제공 `curl.exe`와 네트워크 연결이 필요합니다. 원격 파일을 확인·수정한 뒤 사용하십시오. 다른 BAT 또는 PS1 파일은 필요하지 않습니다.

```bat
REM 전체 저장소 압축 해제 후 저장소 루트에서 실행
Batch\CodexDefaultConfig.bat

REM 이미 다른 CODEX_HOME을 설정했다면 해당 경로에 적용
set CODEX_HOME=D:\CodexProfile
Batch\CodexDefaultConfig.bat
```

## 안전 장치

- 기존 파일과 원본이 **바이트 단위로 같으면 변경하지 않습니다**.
- 내용이 다르면 사용자 확인을 거친 뒤 기존 파일을 `config.toml.bak.YYYYMMDD_HHMMSS_fff` 형식으로 백업합니다. 백업 검증에 실패하면 교체를 중단합니다.
- 새 파일을 같은 디렉터리의 임시 파일로 먼저 복사·비교한 후 교체하고, 설치 후에도 원본과 비교합니다. 실패한 임시 파일은 정리합니다.
- 사용자의 로그인/인증 파일, AGENTS.md, 다른 Codex 설정 파일이나 Unity 프로젝트 파일을 건드리지 않습니다.
- 이 설치는 **수동 실행**만 수행합니다. 백그라운드 자동 동기화나 Codex 자동 재시작은 하지 않습니다.

## 주의사항

이 저장소의 현재 `.codex/config.toml`은 **PC 간 이식이 보장되는 범용 템플릿이 아닙니다**. 다음처럼 실제 컴퓨터·Codex 버전에 종속되는 설정이 포함되어 있습니다.

- `C:\Users\user` 및 `D:\...`의 로컬 절대 경로
- 특정 WindowsApps Codex 앱 빌드에 연결된 `notify`, `node_repl` 경로와 `NODE_REPL_*` 환경 변수
- 프로젝트 신뢰 목록(`[projects.*]`), 로컬 플러그인 마켓플레이스, MCP 서버 및 실행 환경 관련 설정

BAT는 **원본을 그대로 복사**합니다. Windows 사용자명이나 Codex 앱 버전, 경로가 다르면 일부 플러그인·MCP 서버·알림 기능이 동작하지 않을 수 있습니다. 설치 전 설정을 직접 검토하고, 다른 PC에 재사용할 때는 컴퓨터 종속 항목을 조정하십시오. 공개 저장소에는 인증정보·세션 데이터·실행 시 임시 생성된 경로를 게시하지 않는 것이 좋습니다.

**설정 파일 교체는 현재 실행 중인 Codex 세션의 권한이나 모델을 즉시 변경하지 않습니다.** 다시 시작한 뒤 적용 여부를 확인해야 합니다. 구성 내용이 설치된 Codex 버전에서 지원되는지도 별도로 확인해야 합니다.

## 공식 문서

- [Codex 설정 기본 사항](https://developers.openai.com/codex/config-basic)
- [Codex 설정 참조](https://developers.openai.com/codex/config-reference)
