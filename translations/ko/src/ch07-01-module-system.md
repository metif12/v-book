# 모듈 시스템

V 프로그램은 모듈들의 집합입니다. 모듈은 하나의 네임스페이스를 공유하는
`.v` 파일들의 디렉터리입니다: 그 디렉터리의 모든 선언은 어느 파일에 있든
서로를 봅니다. 임포트가 모듈을 연결하고, 점 앞에 쓰는 것이 모듈 이름입니다.

이 설계 덕분에 V 프로젝트는 커져도 읽기 좋게 유지됩니다. 코드를 책임별로
폴더에 나누고, 각 폴더가 하나의 네임스페이스를 가지며, 파일은 명시적인
`import`를 통해서만 다른 폴더에 닿을 수 있습니다.

## 기초

### 프로그램은 모듈이다

모든 `.v` 파일은 어떤 모듈에 속합니다. 진입점은 `main` 모듈의
`fn main()`이고, 모듈 선언이 없는 파일은 `main`의 일부입니다:

```v
fn main() {
    println('hello from module main')
}
```
```output
hello from module main
```

선언을 직접 쓰는 것도 허용되며, 파일이 분명히 진입점이 아닐 때 유용합니다:

```v
module main

fn main() {
    println('explicit module main')
}
```
```output
explicit module main
```

### 모듈 임포트하기

`import`는 다른 모듈을 파일로 가져옵니다. 그런 뒤 모듈 이름을 통해 그 공개 선언들을
호출합니다:

```v
import math

fn main() {
    println(math.sqrt(16))
    println(math.max(2, 7))
}
```
```output
4.0
7
```

임포트는 프로젝트 단위가 아니라 파일 단위입니다. 같은 모듈의 다른 파일도
`math`를 쓰고 싶다면 자체 `import`를 써야 합니다.

### 나만의 모듈

모듈은 코드 옆의 디렉터리일 뿐입니다:

```
my_project/
├── v.mod
├── main.v
└── calc/
    ├── calc.v
    └── extra.v
```

`calc/calc.v`는 모듈을 선언하고, 바깥에서 써도 되는 것에 `pub`을 표시합니다:

```v ignore
module calc

pub const version = '1.0'

pub fn add(a int, b int) int {
    return a + b
}

fn secret() int {
    return 42
}
```

`calc/extra.v`는 같은 모듈의 두 번째 파일입니다. 네임스페이스를 공유하므로
아무것도 임포트하지 않고 `add`와 `secret`을 호출합니다:

```v ignore
module calc

pub fn double(x int) int {
    return add(x, x)
}

pub fn answer() int {
    return secret()
}
```

`main.v`는 디렉터리를 모듈 이름으로 임포트합니다:

```v ignore
import calc

fn main() {
    println(calc.add(2, 3))
    println(calc.double(4))
    println(calc.answer())
    println(calc.version)
}
```

### 프로젝트 실행하기

두 가지 다른 명령이 있고, 그 차이가 중요합니다:

```bash
v run .          # compile every .v file in the main module directory
v run main.v     # compile just this file
```

`v run .`이 프로젝트 명령입니다. `main.v`가 `util.v`에 있는 헬퍼를 호출한다면,
`v run .`만 그것을 봅니다; `v run main.v`는
`unknown function: helper`를 보고합니다. 여러 파일로 된 프로그램을 개발할
때는 `v run .`을 쓰세요.

### 선택적 임포트와 별칭

전체 임포트만 있는 것은 아닙니다. 중괄호는 특정 이름들을 스코프로 가져오고,
`as`는 모듈 이름을 바꿉니다:

```v
import math as m

fn main() {
    println(m.abs(-3))
}
```
```output
3
```

```v
import math { max, min }

fn main() {
    println(max(2, 7))
    println(min(2, 7))
}
```
```output
7
2
```

선택적 임포트도 여전히 모듈 임포트입니다 - 컴파일러는 나열한 모든 이름이 존재하고
공개인지 검사합니다.

### 서브모듈

모듈 디렉터리 안의 디렉터리는 서브모듈입니다. 그 모듈 이름은 자신의 디렉터리
이름이고, 임포트 경로는 둘을 점으로 잇습니다:

```
shapes/
├── shapes.v          module shapes
└── circle/
    └── circle.v      module circle
```

```v ignore
// shapes/circle/circle.v
module circle

import math

pub fn area(r f64) f64 {
    return math.pi * r * r
}

pub fn name() string {
    return 'circle'
}
```

```v ignore
// main.v
import shapes.circle

fn main() {
    println(circle.area(2))
    println(circle.name())
}
```

임포트 경로는 `shapes.circle`이지만, 호출에 쓰는 이름은 마지막 조각입니다:
`shapes.circle.area`가 아니라 `circle.area`.

### v.mod

`v.mod`는 프로젝트의 루트를 표시하고 그것을 설명합니다:

```v ignore
Module {
    name: 'my_project'
    description: 'My first V project'
    version: '0.1.0'
    license: 'MIT'
    dependencies: []
}
```

단순한 빌드에는 필요 없습니다 - `v run .`은 그것 없이도 폴더를 컴파일합니다 -
하지만 VPM, `v link`, 의존성 해석이 그것을 읽으므로, 공유되거나 설치될 모든
프로젝트에는 있어야 합니다. `dependencies` 목록은 인자 없이 `v install`을
실행했을 때 설치되는 것입니다.

### 모듈 초기화

모듈은 `fn init()`을 선언할 수 있습니다. 모듈이 임포트될 때 `main` 전에 한 번
실행됩니다:

```v ignore
// db/db.v
module db

fn init() {
    println('db ready')
}

pub fn connect() string {
    return 'connected'
}
```

`init`은 작게 유지하세요. 임포트의 부작용으로 실행되므로, 호출자가 기대하지
않을 작업을 두기에 좋지 않은 곳입니다.

## 더 깊이 들어가기

- **모듈당 하나의 네임스페이스.** 디렉터리의 모든 파일이 그것을 공유합니다.
  파일 순서는 중요하지 않고, `calc.v`의 비공개 헬퍼는 `extra.v`에서 호출할
  수 있습니다.
- **모듈 이름은 디렉터리 이름과 일치해야 합니다.** 파일이 `module maths`라고
  선언한 `calc` 디렉터리는
  `bad module definition: main.v imports module "calc" but calc/calc.v is defined as module 'maths'`로
  실패합니다.
- **검색 경로**는 프로젝트 폴더, `vlib`(표준 라이브러리), 전역 모듈
  폴더(VMODULES)입니다. 그래서 `import math`는 표준 라이브러리를 찾고
  `import calc`는 여러분의 폴더를 찾습니다.
- **컴파일 시점 위치 상수.** `@MOD`는 현재 모듈 이름, `@FILE`은 현재 파일
  경로입니다:

  ```v
  fn main() {
      println(@MOD)
  }
  ```
```output
main
```

  라이브러리 모듈에서 `@MOD`는 그 모듈의 이름을 출력하고, 프로그램에서는
  `main`을 출력합니다.
- **문서는 가시성을 따릅니다.** `v doc calc`는 모듈의 공개 API - `pub`인
  상수, 함수, 타입, 메서드 - 를 출력하므로, 모듈이 실제로 무엇을 노출하는지
  빠르게 검토하는 방법입니다.
- **표준 라이브러리 이름을 재사용하지 마세요.** `math`라는 로컬 모듈은 C
  수준에서 `vlib/math`와 충돌합니다
  (`conflicting types for 'math__abs'`). 프로젝트에 맞는 고유한 이름을
  고르세요.

## 흔한 실수

| 실수 | 무슨 일이 일어나는가 | 해결 |
|---|---|---|
| `calc` 디렉터리에서 `module maths` | `bad module definition: main.v imports module "calc" but calc/calc.v is defined as module 'maths'` | 모듈 이름을 디렉터리 이름과 같게 만들기 |
| 헬퍼가 `util.v`에 있는데 `v run main.v` | `unknown function: helper` | `v run .` 사용 |
| 모듈을 임포트하고 한 번도 쓰지 않음 | 경고: `module 'os' is imported but never used` | 임포트를 제거하거나 `import os as _` 작성 |
| 표준 라이브러리 이름을 모듈 이름으로 사용 | 빌드 시 C 수준 타입 충돌 | 고유한 모듈 이름 선택 |
| `import shapes.circle`에 `shapes.circle.area()` 호출 | `shapes`에 대한 `unknown function` | `circle.area()` 호출 |
| 임포트하는 함수에 `pub` 빠뜨리기 | `function ... is private` | 선언을 `pub`으로 표시 |

## 레퍼런스

| 형태 | 의미 |
|---|---|
| `module name` | 이 파일의 모듈 선언 (`main`은 선택 사항) |
| `import m` | 모듈 `m` 임포트, `m.fn()`으로 호출 |
| `import m { a, b }` | 모듈 `m` 임포트, `a`와 `b`를 스코프로 가져옴 |
| `import m as x` | 모듈 `m` 임포트, `x.fn()`으로 호출 |
| `import parent.child` | 서브모듈 임포트, `child.fn()`으로 호출 |
| `pub fn f()` | 함수를 다른 모듈로 내보내기 |
| `pub const c = 1` | 상수 내보내기 |
| `pub struct S {}` | 타입 내보내기 |
| `fn init()` | 모듈이 임포트될 때 한 번 실행 |
| `@MOD` / `@FILE` | 현재 모듈 이름 / 파일 경로 |
| `v run .` | 현재 디렉터리의 main 모듈 빌드 및 실행 |
| `v run file.v` | 파일 하나 빌드 및 실행 |
| `v doc m` | 모듈 `m`의 공개 API 출력 |

## 연습 문제

1. `pub fn hello(name string) string`을 가진 `greet` 모듈을 만들고,
   `main.v`에서 임포트한 뒤 `v run .`으로 프로젝트를 실행해 보세요.
2. 하나의 프로그램을 같은 모듈의 두 파일로 나눠 보세요: `util.v`의 비공개
   헬퍼를 `main.v`가 사용합니다. `v run main.v`는 실패하고 `v run .`은
   성공하는지 확인해 보세요.
3. `shapes/circle` 서브모듈을 추가하고 `shapes.circle`로 임포트해 보세요.
   호출이 `shapes.circle.area(2)`가 아니라 `circle.area(2)`인 이유를
   설명해 보세요.

## 다음

[가시성](ch07-02-visibility.md)
