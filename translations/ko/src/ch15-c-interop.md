# Chapter 15: C 인터롭

V는 C로 컴파일되므로 C 인터롭이 유난히 직접적입니다: C 헤더를 포함하고, 필요한 함수를 V 쪽에서 다시 선언하고, 호출합니다. 같은 문이 양방향으로 열립니다 - `@[export]`로 표시된 V 함수는 C에서 링크할 수 있습니다. 이 장은 C 호출하기, C에서 호출되기, 그리고 경계가 안전한지를 결정하는 타입과 메모리 규칙을 다룹니다.

가능하면 `C.` 호출을 `foo.c.v` 이름의 파일에 두세요: 접미사는 그 파일이 백엔드 전용임을 컴파일러(와 독자)에게 알리고, `-Wimpure-v`가 일반 코드로 새어 나온 인터롭을 표시하게 해 줍니다.


## 이 장의 내용

- [C 호출하기](ch15-01-calling-c.md)
- [콜백](ch15-02-callbacks.md)
- [C에서 V 호출하기](ch15-03-calling-v-from-c.md)
- [인라인 어셈블리](ch15-04-inline-assembly.md)

## 더 깊이 들어가기

### C struct

C struct는 `struct C.Name`으로 다시 선언합니다. 사용하는 필드만 있으면 되지만, 그 타입과 순서는 C 정의와 맞아야 합니다. C `int`는 32비트이므로 필드 타입은 `i32`입니다 - V의 `int`는 64비트 타깃에서 64비트입니다:

```v
#include <time.h>

struct C.tm {
	tm_sec  i32
	tm_min  i32
	tm_hour i32
	tm_mday i32
	tm_mon  i32
	tm_year i32
}

fn C.gmtime(&i64) &C.tm

fn main() {
	t := i64(0)
	tm := C.gmtime(&t)
	println('${tm.tm_year + 1900}-${tm.tm_mon + 1}-${tm.tm_mday}')
}
```
```output
1970-1-1
```

에포크는 고정된 타임스탬프이므로 출력이 오늘 날짜에 의존하지 않습니다. `C.gmtime`은 포인터를 반환하고, V가 필드를 자동으로 역참조합니다.

C 타입이 익명 struct의 typedef라면 `@[typedef]`를 추가하세요. `FILE` 같은 불투명 핸들은 이름만 있으면 됩니다 - 필드 없이 - V가 건드리는 것은 포인터뿐이기 때문입니다:

```v ignore
#include <stdio.h>

@[typedef]
struct C.FILE {}

fn C.fopen(const_filename &char, const_mode &char) &C.FILE
fn C.fclose(stream &C.FILE) int
```

### 지시문과 플래그

| 지시문 | 효과 |
|---|---|
| `#include "file.h"` | 생성된 C에 헤더 붙이기 |
| `#include <file.h>` | 시스템 헤더에 대해 같은 일 |
| `#flag -lm` | C 컴파일러/링커에 플래그 전달 |
| `#flag -I/path` | 포함 디렉터리 추가 |
| `#flag -L/path` | 라이브러리 디렉터리 추가 |
| `#flag linux -lm` | Linux 타깃일 때만 플래그 적용 |

각 플래그는 자기 줄에 씁니다. `#include`는 C 쪽에만 영향을 줍니다: V는 호출하는 모든 것에 대해 여전히 `fn C.` 선언이 필요합니다.

### 경계를 넘는 타입

| C | V |
|---|---|
| `int` (struct 필드) | `i32` |
| `int` (함수 시그니처) | `int` |
| `unsigned` / `size_t` | `uint` |
| `float` / `double` | `f32` / `f64` |
| `char*` | `charptr` 또는 `&char` |
| `const char*` | `const_name &char` |
| `void*` | `voidptr` |
| `T*` | `&T` |
| 함수 포인터 | `fn (...) ...` |

`C.int`는 V 표현식에서 쓸 수 있는 타입이 아닙니다 - `C.int(42)`는 알 수 없는 C 함수에 대한 에러입니다. V 자체의 타입을 쓰세요; 위 매핑은 C 쪽이 보게 될 것입니다.

### `unsafe`와 메모리

포인터 캐스트와 C 포인터를 통한 읽기에는 `unsafe`가 필요합니다:

```v ignore
raw := voidptr(0)
ip := unsafe { &int(raw) }   // treat a voidptr as &int
val := unsafe { *ip }        // read through it
```

이것을 건전하게 유지하는 규칙:

- C에 넘긴 포인터는 C가 쓰는 동안 유효해야 합니다. 소유하는 V 값이 스코프를 벗어나게 하지 말고, GC가 그것을 옮기게 하지 마세요.
- V에 저장된 C 포인터는 그것이 가리키는 C 객체보다 오래 살아서는 안 됩니다.
- 각 `unsafe` 블록을 작게 유지하고, 캐스트가 왜 유효한지 주석을 남기세요.

### C를 V로 번역하기

`v translate`는 C 소스를 V로 변환합니다:

```bash
v translate myheader.h
```

외부 C2V 도구에 의존하고, V는 처음 사용할 때 그것을 `~/.vmodules/c2v`로 내려받습니다. 결과는 출발점입니다: 번역된 코드는 종종 정리가 필요하고, V 고유 타입(`char*` 대신 `string`)은 손으로 도입해야 합니다.

## 흔한 실수

| 실수 | 무슨 일이 일어나는가 | 해결 |
|---|---|---|
| `C.int(42)` | 컴파일 에러: 알 수 없는 C 함수 | `i32(42)` 또는 `int(42)` 사용 |
| `c'hello ${name}'` | 텍스트가 그대로 취해짐 | V 문자열을 만들고 `.str` 넘기기 |
| `fn C.` 선언 없음 | 컴파일 에러: 알 수 없는 함수 | C 함수를 V 타입으로 선언 |
| `#include` 누락 | V 에러가 아니라 C 컴파일러 에러 | 헤더 추가 |
| Linux에서 `-lm` 누락 | `sqrt`, `sin`, ...의 링커 에러 | `#flag linux -lm` |
| 다시 선언한 C struct에 `int` 필드 | 64비트에서 틀린 크기와 레이아웃 | `i32` 사용 |
| 소유자가 죽은 뒤 C 포인터 읽기 | 정의되지 않은 동작 | 소유자를 살려 두기 |
| `unsafe` 밖에서 `cstring_to_vstring(p)` | unsafe 호출에 대한 컴파일러 경고 | `unsafe { }`로 감싸기 |

## 레퍼런스

| 형태 | 의미 |
|---|---|
| `#include <x.h>` | C 헤더 포함 |
| `#flag -lm` | 컴파일러/링커 플래그 전달 |
| `fn C.name(args) ret` | C 함수 선언 |
| `c'text'` | C 문자열 리터럴 (보간 없음) |
| `s.str` | V 문자열 뒤의 `char*` |
| `unsafe { cstring_to_vstring(p) }` | C 문자열을 V 문자열로 복사 |
| `struct C.Name { ... }` | C struct 다시 선언 |
| `@[typedef] struct C.Name {}` | typedef된 C struct 다시 선언 |
| `@[export: 'name']` | V 함수를 C로 내보내기 |
| `voidptr` / `byteptr` / `charptr` | 타입 없는 / 바이트 / 텍스트 포인터 |
| `v -shared -o lib.so file.v` | 공유 라이브러리 빌드 |
| `v -o out.c file.v` | 컴파일 대신 C 출력 |
| `v translate file.c` | C를 V로 번역 (C2V 필요) |

## 연습 문제

1. `<stdlib.h>`의 C `abs`를 `int`에 대해 선언하고 호출해 보세요. 그다음 `<math.h>`의 C `fabs`를 `f64`에 대해 호출해 보세요.
2. `fn clamp(x int, lo int, hi int) int` V 함수를 작성하고, `v_clamp`로 내보낸 뒤 공유 라이브러리로 빌드해 보세요. `objdump -p lib.dll | findstr v_clamp`(또는 Unix에서는 `nm`)로 심볼을 확인해 보세요.
3. C의 `qsort`와 V 콜백으로 문자열 배열을 정렬해 보세요. 힌트: 원소는 `&char` 포인터이고, 콜백은 두 `&&char` 값을 `C.strcmp`로 비교합니다.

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

[Chapter 16: 테스팅](ch16-testing.md)
