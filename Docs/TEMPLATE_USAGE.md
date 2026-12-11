# 기존 Unity 개발 규칙 템플릿 사용법

이 저장소의 **루트 `AGENTS.md`와 `MD/`의 11개 Markdown 파일**은 계속 프로젝트에 가져다 쓸 수 있도록 **기존 파일명·위치·내용을 보존**한다. 이 문서는 복사·적용 방법만 설명하며 기존 규칙 자체를 변경하지 않는다.

## 1. 복사할 파일

```text
UnityProject/
├── AGENTS.md
├── MD/
│   ├── READ.md
│   ├── PROJECT_RULES.md
│   ├── FILE.md
│   ├── HISTORY.md
│   ├── GIT.md
│   ├── BUILD.md
│   ├── CODEX_TOOLING.md
│   ├── UNITY_TOOLING.md
│   ├── UNITY_CS_CODING_RULES.md
│   ├── UNITY_ASSEMBLY_RULES.md
│   └── UNITY_ASSET_RULES.md
├── Assets/
├── Packages/
└── ProjectSettings/
```

`AGENTS.md`에서 `MD/*.md`를 상대경로로 참조하므로 **AGENTS.md만 단독으로 복사해 모든 규칙을 적용했다고 판단하지 않는다**. 실제 사용하는 규칙 세트의 경로가 일치하는지 확인한다.

## 2. 새 Unity 프로젝트에 적용

1. Unity 프로젝트 루트를 확인한다: `Assets/`, `Packages/manifest.json`, `ProjectSettings/ProjectVersion.txt`가 있는 경로다. Git 저장소 루트와 다를 수 있다.
2. 대상에 같은 이름의 `AGENTS.md`나 `MD/`가 이미 있는지 확인한다. **기존 사용자 수정 문서를 무조건 덮어쓰지 않는다**.
3. 새 프로젝트이고 파일이 없다면 이 저장소의 루트 [AGENTS.md](../AGENTS.md)와 [MD/](../MD/READ.md)의 필요한 파일을 **원본 구조대로** 복사한다. 일반적으로 11개 문서를 묶음으로 준비해야 참조 누락을 줄일 수 있다.
4. [PROJECT_RULES.md](../MD/PROJECT_RULES.md)의 프로젝트별 기술 스택·입력 시스템·UI·플랫폼·테스트 선택 등은 **실제 프로젝트 정보를 확인한 뒤** 작성한다. 미정값을 임의로 확정하지 않는다.
5. [READ.md](../MD/READ.md)에 따라 작업별로 필요한 문서만 읽고, 파일·Git·빌드·Unity·Codex 관련 권한은 해당 문서에서 확인한다.
6. 실제 Unity 프로젝트를 구현·수정·실행할 때는 [UNITY_TOOLING.md](../MD/UNITY_TOOLING.md)의 적용 조건에 따라 사전 점검한다. **문서 복사 자체는 Unity CLI 실행·업데이트를 의미하지 않는다**.

## 3. 기존 프로젝트에 가져올 때

| 기존 상태 | 권장 조치 |
|---|---|
| `AGENTS.md`가 없음 | 프로젝트의 부모/하위 규칙 확인 후 루트에 배치 |
| `AGENTS.md`가 존재 | 사용자 규칙·하위 규칙과 대조해 **필요한 부분만 병합** |
| `MD/`에 동일 파일이 존재 | 기존 파일과 신규 템플릿을 비교하고 필요한 정책만 선택적으로 반영 |
| 프로젝트 전용 `PROJECT_RULES.md`가 작성되어 있음 | 프로젝트의 확정된 선택을 그대로 보존 |
| 다중 Unity 프로젝트가 한 Git 저장소에 있음 | 실제 프로젝트 루트별 규칙 범위·상위 AGENTS 영향을 확인 |
| `BUILD.md`, `GIT.md` 등 일부 문서 누락 | 없다고 보고하고 필요한 문서를 보완; **이미 적용됐다고 주장하지 않음** |

프로젝트마다 이미 맞춰 둔 `.editorconfig`, `.gitattributes`, `.gitignore`, `.vscode/settings.json`은 **덮어쓰지 말고 병합**한다. Unity `.meta`·씬·프리팹·직렬화 파일은 텍스트 규칙만 적용하기 위해 일괄 변환하지 않는다.

## 4. Codex 설정 파일과 개발 규칙은 다른 대상

- `AGENTS.md`·`MD/`는 **Unity 프로젝트에 적용할 작업 지침**이다.
- 저장소의 [`.codex/config.toml`](../.codex/config.toml)은 **Windows 사용자의 Codex CLI/앱 설정 원본**으로, 프로젝트 규칙과 별개다.
- Codex 설정은 PC 고유의 경로·Plugin·Sandbox·승인값을 포함할 수 있다. 규칙 문서를 복사했다는 이유로 `config.toml`을 대상 프로젝트나 사용자 `CODEX_HOME`에 자동 덮어쓰지 않는다.
- 명시적으로 설정을 적용하고 싶다면 [Codex 기본 설정 적용 도구 설명서](../Batch/CodexDefaultConfig_README.md)를 먼저 확인한다.

## 5. 복사 후 검증

- `AGENTS.md`에서 연결되는 문서 파일이 실제로 존재하는가?
- `PROJECT_RULES.md`의 프로젝트별 선택이 실제 Unity Editor·패키지·플랫폼과 일치하는가?
- 기존 수정본·Git 변경사항·사용자 에셋·GUID가 보존됐는가?
- 파일 인코딩과 줄바꿈을 [FILE.md](../MD/FILE.md) 정책에 맞춰 **실제로 수정한 파일만** 처리했는가?
- 실제 컴파일·테스트·Editor 연결을 수행했는지, 단순 정적 점검인지 결과를 구분했는가?

기존 템플릿 사용 방법은 [오프라인 파일별 안내 HTML](../TemplateMD_파일별_사용_가이드.html)에서도 확인할 수 있다. 파일별 안내 HTML과 실제 프로젝트에 복사한 규칙이 다르면 **현재 프로젝트에 실제로 배치된 파일과 사용자 정책**을 기준으로 판단한다.
