# Calling C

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

## C 문자열 리터럴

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

## V 문자열을 C에 넘기기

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

## 가변 인자 C 함수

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
