# 프로젝트 구조

V 프로젝트는 디렉터리입니다. V는 그 안의 `.v` 파일들을 컴파일하고, 하위 디렉터리에서 모듈을 찾고, 프로젝트의 이름과 의존성을 알아야 할 때 루트의 `v.mod`를 읽습니다.

## 가장 작은 프로젝트

```
my_project/
├── v.mod
└── main.v
```

```v
module main

fn main() {
    println('Hello World!')
}
```
```output
Hello World!
```

`module main`은 이 파일이 실행 파일 모듈의 일부임을 선언하고, `fn main()`은 진입점입니다. 폴더 안에서 `v run .`을 실행하면 빌드하고 실행합니다.

## 모듈은 디렉터리다

하위 디렉터리가 곧 모듈이며, `module <name>`은 디렉터리 이름과 일치해야 합니다:

```
my_project/
├── main.v
├── math/
│   └── vector.v     // module math
└── text/
    └── wrap.v       // module text
```

```v ignore
import math

fn main() {
    println(math.add(2, 3))
}
```

V의 표준 라이브러리도 같은 규칙을 따릅니다: `vlib/os/`는 `module os`입니다. 모듈 검색 경로는 프로젝트 폴더가 먼저, 그다음 `vlib`, 그다음 전역 모듈 폴더입니다 - 그래서 같은 이름의 설치된 패키지를 로컬 모듈이 가리는 것입니다.

## v.mod

루트에 있는 매니페스트입니다. 파일 하나짜리 프로젝트에는 선택 사항이고, 배포하거나 패키지에 의존하는 무엇이든 유용합니다 - [v.mod](ch02-02-vmod.md)를 참조하세요.

## 테스트는 코드 옆에 산다

`_test.v`로 끝나는 파일은 같은 모듈에 속하고 `v test .`로 실행됩니다:

```
my_project/
├── math/
│   ├── vector.v
│   └── vector_test.v
```

## 프로젝트 생성하기

```bash
v init
```

`v init`은 현재 디렉터리에 프로젝트 뼈대를 만듭니다(몇 가지 질문을 합니다): Hello World가 들어 있는 `main.v`, 폴더 이름을 딴 `v.mod`, 그리고 `.gitignore`입니다. `v new my_project`는 새 폴더에서 같은 일을 합니다. AI 코딩 에이전트를 위한 `AGENTS.md`도 원한다면 `--agents-md`를 추가하세요.

## 실제 예: 이 책

```
v-book/
├── v.mod                # the project manifest
├── src/                 # the book's Markdown pages
├── site/                # the site generator (V)
├── tools/               # CI gates (V scripts)
├── static/              # CSS, JS, images
└── translations/        # 16 translated editions
```

`v run site`는 `site/`의 생성기를 실행합니다. `site/`는 다른 실행 가능한 프로젝트와 마찬가지로 `main.v`가 있는 폴더입니다.

## 더 깊이 들어가기

- `v run <dir>`는 디렉터리의 `main.v`를 실행합니다 - 현재 디렉터리라면 `v run .`.
- 같은 디렉터리의 파일들만 모듈을 공유합니다. 임포트는 디렉터리를 넘어갑니다.
- 플랫폼별 코드는 `*_windows.v`, `*_linux.v` 파일에 둡니다 - V가 알맞은 파일을 자동으로 고릅니다.
- `.vsh` 확장자의 스크립트는 프로젝트 모듈이 아니라 실행 가능한 도구입니다 - `tools/code_check.vsh`가 그렇게 동작합니다.

## 흔한 실수

| 실수 | 무슨 일이 일어나는가 | 해결 |
|---|---|---|
| `bar`라는 디렉터리에서 `module foo` | 임포트가 아무것도 가리키지 않음 | 디렉터리나 모듈 이름 바꾸기 |
| 한 모듈에 `main` 함수 두 개 | 컴파일 에러 | 프로그램당 진입점은 하나 |
| 하위 디렉터리 안에서 `v run` 실행 | 그 폴더만 빌드하고, 진입점이 없으면 실패 | 프로젝트 루트에서 실행 |

## 연습 문제

1. `v init`으로 프로젝트를 만들고, `greet/` 모듈을 추가한 뒤 `main.v`에서 임포트해 보세요.
2. 루트에서 `v run .`을 실행한 뒤 `greet/` 안에서 실행하고 비교해 보세요.
3. `v test .`는 어디에서 테스트를 찾나요?

## 다음

[v.mod](ch02-02-vmod.md)
