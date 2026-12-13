# Chapter 16: C 인터롭

V는 C로 컴파일되므로 C 인터롭이 유난히 직접적입니다: C 헤더를 포함하고, 필요한 함수를 V 쪽에서 다시 선언하고, 호출합니다. 같은 문이 양방향으로 열립니다 - `@[export]`로 표시된 V 함수는 C에서 링크할 수 있습니다. 이 장은 C 호출하기, C에서 호출되기, 그리고 경계가 안전한지를 결정하는 타입과 메모리 규칙을 다룹니다.

가능하면 `C.` 호출을 `foo.c.v` 이름의 파일에 두세요: 접미사는 그 파일이 백엔드 전용임을 컴파일러(와 독자)에게 알리고, `-Wimpure-v`가 일반 코드로 새어 나온 인터롭을 표시하게 해 줍니다.

## 기초

### C 함수 호출하기

```v
#flag linux -lm
#include <math.h>

fn C.sqrt(f64) f64

fn main() {
	println(C.sqrt(16.0))
}
```
```output
4.0
```

세 줄이 일을 합니다:

- `#include <math.h>`는 생성된 C에 그대로 붙으므로, C 컴파일러가 진짜 선언을 봅니다.
- `fn C.sqrt(f64) f64`는 호출할 함수만 V 타입으로 다시 선언합니다. V는 헤더를 파싱하지 않으므로, 이 줄을 쓰기 전까지 `sqrt`에 대해 아무것도 모릅니다. 본문은 필요 없습니다 - 구현은 C 라이브러리에 있습니다.
- `#flag linux -lm`은 Linux에서만 `-lm`을 C 링커에 넘깁니다. 거기서 `sqrt`는 수학 라이브러리에 있기 때문입니다. Windows에서는 그 줄이 무시되고 프로그램은 여전히 빌드됩니다.

`C.` 선언에서 매개변수 이름은 선택입니다; 타입만 중요한 것입니다.

### C 문자열 리터럴

텍스트를 받는 C 함수는 보통 `char*`를 받습니다. V에서는 `c'...'`로 C 문자열 리터럴을 씁니다 - 그것은 널 종료 C 문자열이지, V 문자열이 아닙니다:

```v
#include <stdio.h>

fn C.puts(byteptr) int

fn main() {
	C.puts(c'Hello, World!')
}
```
```output
Hello, World!
```

`byteptr`은 원시 바이트에 대한 포인터입니다 - `puts`가 C 문자열 인자로 받는 타입입니다. `c'...'`는 일반 V 문자열과 달리 **보간하지 않습니다**:

```v
#include <stdio.h>

fn C.puts(byteptr) int

fn main() {
	name := 'V'
	println(name)
	C.puts(c'hello ${name}')
}
```
```output
V
hello ${name}
```

`hello ${name}`이라는 리터럴 텍스트를 출력합니다. 먼저 V 쪽에서 문자열을 만든 뒤, 그 C 표현을 넘기세요.

### V 문자열을 C에 넘기기

V 문자열은 널 종료이고, 그 `str` 필드가 기반 `char*`입니다. 매개변수를 `charptr`(또는 `&char`)로 선언하고 `s.str`을 넘기세요:

```v
#include <string.h>

fn C.strlen(charptr) uint

fn main() {
	s := 'hello'
	println(s.len)
	println(C.strlen(charptr(s.str)))
	println(C.strlen(c'world'))
}
```
```output
5
5
5
```

`uint`는 반환 값에 대해 C의 `size_t`와 맞습니다. C가 포인터를 쓰는 동안 V 문자열이 살아 있어야 합니다 - 여기서는 호출이 `s`가 스코프를 벗어나기 전에 반환하므로 보장됩니다.

반대 방향으로는 `cstring_to_vstring`이 C 문자열을 V 문자열로 복사합니다. V가 포인터의 유효성이나 종료를 검사할 수 없으므로 unsafe입니다:

```v
#include <stdlib.h>

fn C.getenv(&char) &char

fn main() {
	p := C.getenv(c'PATH')
	if p == unsafe { nil } {
		println('PATH is not set')
		return
	}
	s := unsafe { cstring_to_vstring(p) }
	println(s.len > 0)
}
```
```output
true
```

### 가변 인자 C 함수

`printf`와 그 가족은 포맷과 가변 개수의 인자를 받습니다. V는 그것들을 `...voidptr`로 선언하고, 포맷 매개변수는 `const_format &char`로 선언해 `const`가 사라지지 않게 합니다:

```v
#include <stdio.h>

fn C.printf(const_format &char, ...voidptr) int

fn main() {
	name := 'V'
	C.printf(c'hello %s\n', name.str)
	C.printf(c'number %d\n', 42)
}
```
```output
hello V
number 42
```

V 문자열에는 `name.str`을, 숫자에는 값 자체를 넘기세요. C 컴파일러는 포맷과 인자를 대조할 수 없습니다 - 잘못된 `%` 지정자는 V 에러가 아니라 정의되지 않은 동작입니다.

### 콜백

함수 포인터를 받는 C 함수는 시그니처가 맞는 V 함수를 받아들입니다. `atexit`이 가장 작은 예입니다:

```v
#include <stdio.h>
#include <stdlib.h>

fn C.atexit(fn ())

fn goodbye() {
	println('goodbye from V')
}

fn main() {
	C.atexit(goodbye)
	println('main ends')
}
```
```output
main ends
goodbye from V
```

더 흥미로운 경우는 `qsort`입니다. C가 비교 함수를 여러 번 호출합니다:

```v
#include <stdlib.h>

fn C.qsort(base voidptr, nmemb uint, size uint, compar fn (const_a voidptr, const_b voidptr) int)

fn compare(a voidptr, b voidptr) int {
	va := unsafe { &int(a) }
	vb := unsafe { &int(b) }
	return *va - *vb
}

fn main() {
	mut nums := [3, 1, 2]
	C.qsort(nums.data, nums.len, sizeof(int), compare)
	println(nums)
}
```
```output
[1, 2, 3]
```

콜백은 타입 없는 포인터를 받으므로, `unsafe` 안에서 `&int`로 되돌려 캐스트합니다. `nums.data`는 배열의 버퍼, `nums.len`은 길이, `sizeof(int)`는 원소 크기입니다 - 셋 다 `qsort`가 기대하는 것입니다.

### C에서 V 호출하기

C가 보아야 할 함수를 `@[export: 'name']`으로 표시하세요:

```v no_run
@[export: 'v_add']
fn add(a int, b int) int {
	return a + b
}
```

공유 라이브러리로 빌드하세요:

```bash
v -shared -o libvmath.so mylib.v
```

C 쪽에서는 내보낸 심볼이 `v_add`입니다:

```c
#include <stdio.h>

// V's int is 64-bit on 64-bit targets: match it with long long.
extern long long v_add(long long a, long long b);

int main() {
	printf("%lld\n", v_add(2, 3));
	return 0;
}
```

```bash
gcc main.c libvmath.so -o main
```

`@[export]` 함수만 라이브러리에서 보입니다 - 평범한 V 함수는 그렇지 않습니다. C 쪽이 더 큰 빌드의 일부라면, V에 C 소스를 요청해 직접 컴파일할 수도 있습니다:

```bash
v -o out.c mylib.v
```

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

## 다음

[Chapter 17: 고급 기능](ch17-advanced-features.md)
