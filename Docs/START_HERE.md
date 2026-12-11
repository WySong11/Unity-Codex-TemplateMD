# 시작하기 — Unity-Codex-TemplateMD

이 저장소는 **Unity·Codex 개발 환경 설정, 도구 관리, 기술 자료와 재사용 가능한 게임 개발 규칙**을 한곳에서 찾기 위한 자료실이다. 루트의 `AGENTS.md`와 `MD/` 파일은 **Unity 프로젝트에 그대로 복사해 사용할 기존 템플릿**이며, 이 안내 문서는 해당 규칙을 대체하지 않는다.

> 안전 원칙: 문서를 읽거나 저장소를 복제하는 것만으로 도구 설치·업데이트·Codex 설정 덮어쓰기·Git 명령·Unity Editor 테스트가 실행되지는 않는다.

## 1. 목적에 따라 바로 시작하기

| 하고 싶은 작업 | 먼저 열 문서·파일 | 참고 |
|---|---|---|
| 새 Windows PC에서 개발 환경 확인 | [개발 환경 설정](ENVIRONMENT_SETUP.md) | 설치 버전·경로·사용 권한 확인 |
| Codex 기본 설정 검토·적용 | [설정 파일](../.codex/config.toml) · [적용 도구 안내](../Batch/CodexDefaultConfig_README.md) | PC 전용 경로가 포함될 수 있음; 적용 전 검토 |
| Codex CLI 명령 배우기 | [Codex CLI 명령어 HTML](../Codex_CLI_명령어_가이드.html) | 버전별 상세 내용·검색·복사 |
| Unity CLI 명령 배우기 | [Unity CLI 명령어 HTML](../Unity_CLI_명령어_가이드.html) | 설치본의 `--help`와 비교 |
| 도구 업데이트·상태 점검 | [도구 목록](TOOLS_CATALOG.md) | 읽기 전용 Check와 실제 Update를 구분 |
| 기존 규칙을 Unity 프로젝트에 적용 | [템플릿 사용 가이드](TEMPLATE_USAGE.md) | 루트 `AGENTS.md` + `MD/`의 상대경로 보존 |
| 이 저장소의 문서·도구 유지 관리 | [유지보수 기준](MAINTENANCE.md) | 실제 동작 변화만 반영 |

## 2. 저장소 구성

| 위치 | 역할 | 현재 운영 방식 |
|---|---|---|
| [`AGENTS.md`](../AGENTS.md) | Unity 프로젝트 작업 규칙의 진입점 | **기존 파일·경로 유지** |
| [`MD/`](../MD/READ.md) | C#·에셋·Git·빌드·도구 운영 등 규칙 문서 11개 | **기존 파일·경로 유지** |
| [`.codex/config.toml`](../.codex/config.toml) | Codex 기본 설정 원본 | **기존 파일 유지·자동 적용 없음** |
| [`Batch/`](TOOLS_CATALOG.md) | Windows 설치·업데이트·진단 도구 | **기존 BAT/PS1 유지** |
| [Codex CLI HTML](../Codex_CLI_명령어_가이드.html) | Codex 명령어 참고서 | **기존 검색·복사 기능 유지** |
| [Unity CLI HTML](../Unity_CLI_명령어_가이드.html) | Unity 명령어 참고서 | **기존 내용 유지** |
| `Docs/` | 환경 설정·자료 탐색·템플릿 사용·유지보수 안내 | **신규 안내 문서 5개** |
| [`README.md`](../README.md) | 저장소의 통합 안내 | 탐색 링크와 기존 주요 기능을 함께 안내 |

## 3. 처음 사용하는 권장 순서

1. [개발 환경 설정](ENVIRONMENT_SETUP.md)에서 설치된 도구·경로를 먼저 **읽기 전용**으로 확인한다.
2. 필요한 명령과 설치·갱신 방법은 [도구 목록](TOOLS_CATALOG.md)에서 선택해 해당 BAT/PS1 설명서를 읽는다.
3. `.codex/config.toml`은 사용자 설정과 비교한 뒤에만 적용한다. 복사·적용 과정에서 기존 파일을 조용히 덮어쓰지 않는다.
4. Unity 프로젝트에 규칙을 적용하려면 [템플릿 사용 가이드](TEMPLATE_USAGE.md)에 따라 기존 `AGENTS.md`·`MD/`를 한 묶음으로 관리한다.
5. 기술 자료와 버전이 달라졌다면 [유지보수 기준](MAINTENANCE.md)을 사용한다.

## 4. 별도 저장소와의 역할 경계

- **이 저장소:** 개발 환경 설정 원본, 설치·업데이트 안내, 명령어 기술 자료, **프로젝트에 복사할 규칙 템플릿**을 제공한다.
- **개별 Unity 프로젝트:** 실제 게임 코드·에셋 및 프로젝트에 적용되는 규칙을 가진다.
- **별도의 Harness 저장소:** Hook 수명주기, 검증 실행기, 품질 게이트 및 테스트를 유지할 수 있다. 이 자료실을 Harness의 실행 저장소로 자동 전환하지 않는다.

현재 저장소의 `AGENTS.md`는 Unity 프로젝트에 복사해 쓰는 **기존 템플릿 문서**다. 따라서 문서 안내서를 추가했다는 이유만으로 루트 `AGENTS.md`를 자료실 전용 규칙으로 교체하지 않는다.
