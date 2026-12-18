# VPM

VPM은 V의 패키지 레지스트리이고, 그것과 대화하는 도구들은 컴파일러와 함께
배포됩니다. 따로 설치할 것은 없습니다: `v install`, `v search`, `v update`
등은 모두 `v`의 하위 명령입니다. 패키지는 그저 모듈이므로, 사용하는 모습은
표준 라이브러리 모듈을 임포트하는 것과 똑같습니다.

## 기초

### 설치하기

```bash
v install PACKAGE
```

패키지는 VMODULES - 전역 모듈 폴더 - 로 내려받아집니다. 정확한 위치는
`v env`로 확인하세요; Windows에서는 사용자 프로필 아래
(`...\.vmodules`)이고, `VMODULES` 환경 변수로 재정의할 수 있습니다.

설치한 뒤에는 이름으로 모듈을 임포트합니다:

```v ignore
import mypackage

fn main() {
    println(mypackage.hello())
}
```

소스에는 어떤 경로도 나타나지 않습니다. V는 모듈 검색 경로를 통해 이름을
해석합니다: 프로젝트 폴더 먼저, 그다음 `vlib`, 그다음 VMODULES.

### 검색하기

```bash
v search json
```

`v search`는 레지스트리에 질의하고 일치하는 패키지를 출력합니다. 카탈로그는
끊임없이 바뀌므로, 기억나는 이름을 믿지 말고 설치 전에 검색하세요.

### 설치된 것 관리하기

```bash
v list                 # everything installed
v outdated             # installed modules that have newer versions
v show PACKAGE         # details of a package on VPM
v update PACKAGE       # update one
v update               # update all
v upgrade              # upgrade all outdated modules
v remove PACKAGE       # uninstall one
```

`v update`와 `v remove`는 프로젝트 안에서 실행되면 프로젝트의 `v.mod.lock`도
다시 씁니다. 그래서 잠금 파일이 설치된 것과 일관되게 유지됩니다.

### v.mod의 의존성

프로젝트는 필요한 것을 `v.mod`에 기록합니다:

```v ignore
Module {
    name: 'my_project'
    description: 'My first V project'
    version: '0.1.0'
    license: 'MIT'
    dependencies: []
}
```

패키지가 거기에 나열되어 있으면, 인자 없는 `v install`이 그것들을 모두
설치합니다:

```bash
v install
```

의존성 문자열은 버전이거나 범위일 수 있고, 매니페스트는 설치할 것 이상을 말할 수 있습니다:

```v ignore
Module {
    dependencies: ['vsl@^0.1.47', 'nedpals.args@>=0.4.0 <0.6.0']
    dev_dependencies: ['markdown'] // needed by this project, not by its users
    min_v: '0.5.3'                 // refuse to resolve on an older V
}
```

VPM은 모든 요구 사항을 만족하는 태그된 릴리스를 고르고, 서로 충돌하면 더 오래된 릴리스로 되짚어 갑니다. 루트 매니페스트의 `dependency_overrides`는 그래프 전체에 걸쳐 한 패키지의 버전을 강제할 수 있습니다.

해석된 커밋은 `v.mod` 옆의 `v.mod.lock`에 기록됩니다. 프로젝트의 모든
체크아웃이 같은 의존성 버전으로 빌드되기를 원할 때 잠금 파일을
커밋하세요.

## 더 깊이 들어가기

### 로컬 설치

`v install --local`은 패키지를 VMODULES 대신 프로젝트 자체의 모듈 폴더 -
`v.mod`가 있는 폴더 - 에 넣습니다:

```bash
v install --local PACKAGE
```

이렇게 하면 프로젝트가 자족적이 되고 의존성이 체크아웃의 일부가 됩니다.
`--locked`는 `v.mod.lock`과 다르게 의존성을 해석하는 것을 거부하며, 보통
CI가 원하는 것이 바로 그것입니다.

범위를 쓰는 프로젝트는 더 정밀한 업데이트가 가능합니다: `v update -p PACKAGE --precise REF`는 모든 제약을 확인하면서 정확히 하나의 ref를 고르고, `v update --latest`는 직접 요구 사항을 가장 새롭게 해석 가능한 안정 릴리스의 캐럿 범위로 넓힙니다. `v install --frozen`은 잠금 파일을 쓰지 않고 사용합니다. 버전이 *왜* 선택되었는지 보려면 `v why PACKAGE`가 각 부모의 제약을 보여 주고, `v mod graph`가 의존성 간선을 버전과 함께 출력합니다.

### 개발 중인 모듈 링크하기

편집 중인 모듈은 설치된 것이 아닙니다 - 링크됩니다. `v link`는 현재
프로젝트를 `v.mod`의 `name` 필드를 사용해 VMODULES에 심볼릭 링크합니다:

```bash
cd mymodule
v link
# now other projects can `import mymodule`
v unlink
```

라이브러리와 소비자를 동시에 개발하는 워크플로입니다: 라이브러리를
고치고, 소비자를 실행하고, 변경을 즉시 확인합니다.

### 이 모듈은 왜 여기 있나?

두 명령이 서로 다른 출처로 비슷한 질문에 답합니다:

```bash
v mod why mymodule    # the import chain that brings it into the build
v mod graph           # dependency edges declared in v.mod
v why                 # the v.mod dependency graph
```

`v mod why`는 실제 `import` 문을 읽으므로 빌드를 설명합니다. `v why`는
`v.mod` 매니페스트를 읽고, 네트워크를 전혀 건드리지 않으며, 선언된
의존성 - 더 이상 아무것도 임포트하지 않는 것까지 포함해 - 을 설명합니다.

### 버전 범위와 다른 출처

```bash
v install vsl@^0.1.47            # a version range
v install --git https://example.com/foo.git
v install --once PACKAGE        # only if not already installed
```

범위는 모든 요구 사항을 만족하는 태그를 고르고, 필요하면 릴리스들을
오가며 되짚습니다(backtracking). 해석에 실패하면 설치된 것을 바꾸기 전에
요구 사항 체인을 출력합니다.

### 도구 실행하기

패키지는 라이브러리가 아니라 프로그램일 수도 있습니다:

```bash
v tool            # list the tool modules that can be seen
v tool greet      # build and run the module named greet
```

`v tool NAME`은 임포트가 이름을 해석하는 방식 그대로 해석하므로, 같은
조회 규칙이 적용됩니다. 모듈 검색 경로의 코드를 빌드하고 실행합니다 -
패키지를 설치할 때 이미 두는 것과 같은 신뢰입니다.

## 흔한 실수

| 실수 | 무슨 일이 일어나는가 | 해결 |
|---|---|---|
| 설치하지 않은 모듈 임포트 | `cannot import module "nosuchmodule" (not found)` | `v install PACKAGE` |
| VMODULES의 파일을 직접 편집 | 다음 업데이트에서 변경이 사라지고 버전 관리에도 없음 | 폴더에서 개발하고 `v link` |
| `v.mod`에 의존성 나열 잊기 | 다른 기계에서 빌드를 재현할 수 없음 | `dependencies`에 추가하고 `v.mod.lock` 커밋 |
| `v why`가 임포트를 읽는다 기대 | `v.mod` 매니페스트만 읽음 | `v mod why` 사용 |
| 프로젝트 안에서 `v update` 실행 후 잠금 diff 무시 | `v.mod.lock`이 업데이트와 함께 바뀜 | 잠금 변경을 검토하고 커밋 |
| 패키지 이름이 비어 있다고 가정 | 레지스트리는 변하고 이름은 이미 쓰일 수 있음 | 먼저 `v search` |

## 레퍼런스

| 명령 | 목적 |
|---|---|
| `v install PACKAGE` | 패키지 하나를 VMODULES에 설치 |
| `v install` | `v.mod`의 모든 것 설치 |
| `v install --local PACKAGE` | 프로젝트 폴더에 설치 |
| `v search TERM` | VPM 검색 |
| `v list` | 설치된 패키지 목록 |
| `v outdated` | 업데이트가 있는 패키지 목록 |
| `v show PACKAGE` | 패키지 세부 정보 표시 |
| `v update [PACKAGE]` | 하나 또는 모두 업데이트 |
| `v upgrade` | 오래된 모든 모듈 업그레이드 |
| `v remove [PACKAGE]` | 하나 또는 모두 제거 |
| `v link` / `v unlink` | 현재 프로젝트를 VMODULES에 추가 / 제거 |
| `v mod why MODULE` | 모듈의 임포트 체인 표시 |
| `v why` | `v.mod` 의존성 그래프 표시 |
| `v tool [NAME]` | 도구 모듈 목록 또는 실행 |
| `v env` | VMODULES, VROOT 및 관련 경로 출력 |

## 연습 문제

1. 관심 있는 주제로 `v search`를 실행하고, 패키지를 설치한 뒤, 임시
   프로젝트에서 임포트해 보세요.
2. `v.mod`에 의존성을 추가한 뒤 인자 없는 `v install`을 실행하고
   `v.mod.lock`이 생기는지 확인해 보세요.
3. 작은 모듈을 만들어 VMODULES에 `v link`하고, 두 번째 프로젝트에서
   사용한 뒤, `v unlink`하고 임포트가 실패하는 것을 관찰해 보세요.

## 다음

[Chapter 8: 컬렉션](ch08-collections.md)
