# 부록 E: V와 C 인터롭 레퍼런스

V는 C를 거쳐 컴파일되므로 C와 대화하는 것은 직접적입니다: 헤더를 포함하고, 함수를 선언하면 V가 호출을 생성합니다. 이 부록은 빠른 레퍼런스이고, 안내 투어는 [Chapter 16: C 인터롭](ch16-c-interop.md)입니다.

첫날부터 따르면 좋은 관례: `C.` 호출은 `foo.c.v` 이름의 파일에 두세요 (`JS.` 호출은 `foo.js.v`에). 그러면 컴파일러가 어느 코드가 백엔드 전용인지 알고, `-Wimpure-v`가 일반 코드로 새어 나온 인터롭 호출을 표시할 수 있습니다.

## 헤더 포함과 플래그 전달

```v ignore
#include "myheader.h"
#flag -lm
#flag -I/path/to/include
#flag -L/path/to/lib
```

`#include`는 C 헤더를 생성된 C에 붙입니다. `#flag`는 이 모듈을 위해 C 컴파일러에 플래그 하나를 넘깁니다 - 라이브러리(`-l`), 포함 경로(`-I`), 라이브러리 경로(`-L`).

## C 함수 선언

C 함수는 이름에 `C.`가 붙고 본문이 없는 V 함수처럼 선언합니다:

```v ignore
fn C.my_c_function(int) int
fn C.sqrt(f64) f64
```

실제로 실행되는 예:

```v
#flag -lm
#include "math.h"

fn C.sqrt(f64) f64

fn main() {
    println(C.sqrt(16.0))
}
```
```output
4.0
```

## 경계를 넘는 타입

| C | V |
|---|---|
| `int` | `int` |
| `float` | `f32` |
| `double` | `f64` |
| `void*` | `voidptr` |
| `T*` | `&T` |

C 문자열 리터럴은 `c'text'`로 씁니다.

## V 함수를 C로 내보내기

```v ignore
@[export: 'my_v_function']
fn my_v_function(x int) int {
	return x * 2
}
```

C 쪽에서는 `my_v_function`이라는 이름의 함수가 보입니다.

## 메모리 규칙

- C에 넘긴 V 포인터는 C가 들고 있는 동안 해제되거나 옮겨져서는 안 됩니다.
- V 객체가 스코프를 벗어난 뒤 C가 포인터를 붙들고 있어서는 안 됩니다.
- 각 `unsafe` 블록을 가능한 한 작게 유지하고, 왜 건전한지 주석을 남기세요.

## 빌드

```bash
v main.v                      # default C backend
v -cc gcc main.v              # choose the C compiler
v -cflags "-O2" main.v        # extra C compiler flags
v -shared -o libmylib.so mylib.v   # build a shared library
```

## 레퍼런스

| 형태 | 의미 |
|---|---|
| `#include "x.h"` | C 헤더 포함 |
| `#flag -lm` | C 컴파일러에 플래그 전달 |
| `fn C.f(int) int` | C 함수 선언 |
| `c'text'` | C 문자열 리터럴 |
| `@[export: 'name']` | V 함수를 C 이름으로 내보내기 |
| `voidptr` | 타입 없는 C 포인터 |
| `unsafe { ... }` | 컴파일러가 검사할 수 없는 포인터 작업 |

## 다음

[부록 F: 번역](appendix-f-translations.md)
