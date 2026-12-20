# Chapter 12: 고급 기능

V의 대부분은 평범한 코드입니다: 값, 함수, 제어 흐름. 이 장은 그 위의 층 - 프로그램이 아직 컴파일되는 동안 실행되는 언어의 부분들 - 을 다룹니다. 어트리뷰트는 컴파일러에게 선언에 대한 무언가를 알려 주고, `$if`와 `$for`는 프로그램이 무엇을 담을지 결정하며, 연산자 오버로딩과 컴파일 시점 리플렉션은 타입이 스스로를 설명하게 합니다. 잘 쓰면 중복을 없애고 런타임 비용이 들지 않습니다.


## 이 장의 내용

- [어트리뷰트](ch12-01-attributes.md)
- [컴파일 타임 조건](ch12-02-compile-time-conditions.md)
- [컴파일 타임 루프](ch12-03-compile-time-loops.md)
- [Operator Overloading](ch12-04-operator-overloading.md)

## 흔한 실수

| 실수 | 무슨 일이 일어나는가 | 해결 |
|---|---|---|
| 값을 반환하는 함수에 `@[if debug]` | 컴파일 에러: 값을 반환하지 않는 함수만 `@[if debug]` 태그를 가질 수 있음 | 매개변수로 반환하거나 `$if`를 본문 안으로 옮기기 |
| `$for x in some_array` | 본문이 조용히 한 번도 실행되지 않음 - `$for`는 런타임 루프가 아님 | 배열에는 일반 `for` 사용 |
| `println('${u.$(field.name)}')` | 파싱 에러: 예상치 못한 토큰 `${`, 이름 기대 | 지역 변수로 읽기: `value := u.$(field.name)` |
| `>`나 `!=` 정의하기 | 컴파일 에러: `==`와 `<`에서 자동 생성됨 | `==`와 `<`를 정의 |
| `unsafe` 밖에서 `@[unsafe]` 함수 호출 | 경고: `unsafe` 블록에서 호출해야 함 | 호출을 `unsafe { }`로 감싸기 |
| `$if sizeof(int) == 1` | 컴파일 에러: 조건을 컴파일 시점에 평가할 수 없음 | 런타임 `if`를 쓰거나, 지원되는 `$if` 안에서 `$compile_error` 사용 |

## 레퍼런스

### 어트리뷰트

| 어트리뷰트 | 효과 |
|---|---|
| `@[deprecated]` | 선언이 쓰이는 곳에서 경고 |
| `@[deprecated: 'reason']` | 같음, 경고에 이유 포함 |
| `@[inline]` / `@[noinline]` | C 컴파일러에게 인라인(또는 인라인하지 않기) 요청 |
| `@[unsafe]` | 함수를 unsafe로 표시; `unsafe` 밖의 호출자에게 경고 |
| `@[if flag]` | `flag`가 성립할 때만 선언 컴파일; 함수는 아무것도 반환하지 않아야 함 |
| `@[direct_array_access]` | 함수 안의 배열 인덱스를 신뢰하고 경계 검사 생략 |
| `@[heap]` | struct를 항상 힙에 할당 ([Chapter 4](ch04-ownership-and-memory.md) 참조) |
| `@[packed]` | 패딩 없이 struct 필드 배치 ([Chapter 4](ch04-ownership-and-memory.md) 참조) |

### 컴파일 시점 형태

| 형태 | 의미 |
|---|---|
| `$if cond { } $else { }` | 맞는 분기만 컴파일 |
| `$if flag ? { }` | `-d flag`로 분기 |
| `$if cond { a } $else { b }` | 같음, 표현식으로 |
| `$for field in T.fields` | struct 필드 위에서 펼치기 |
| `$for e in T.values` | enum 값 위에서 펼치기 |
| `$for v in T.variants` | sum type 변형 위에서 펼치기 |
| `$for m in T.methods` | 메서드 위에서 펼치기 |
| `$for a in T.attributes` | 선언 어트리뷰트 위에서 펼치기 |
| `$for part in 'a/b'.split('/')` | 컴파일 시점 문자열 분할 위에서 펼치기 |
| `$d('name', default)` | `-d name=value`의 값 읽기 |
| `$(field.name)` | 리플렉션된 이름으로 필드 접근 |
| `$method(args)` | 리플렉션된 이름으로 메서드 호출 |
| `$embed_file(path)` | 컴파일 시점에 파일을 실행 파일에 임베드 |
| `$compile_error('msg')` / `$compile_warn('msg')` | 컴파일 중단 / 경고 |

### `$if` 조건

| 조건 | 참일 때 |
|---|---|
| `windows`, `linux`, `macos` | 그 OS를 위한 빌드 |
| `x64` | 64비트 타깃을 위한 빌드 |
| `debug` | `-g`로 빌드됨 |
| `test` | `v test`로 빌드됨 |
| `prealloc` | `-prealloc`으로 빌드됨 |
| `autofree` | `-autofree`로 빌드됨 |
| `ownership` | `-ownership`으로 빌드됨 |
| `gcboehm` | Boehm 컬렉터 사용 중 |
| `vgc` | V 자체 컬렉터 사용 중 |
| `myflag ?` | `-d myflag`로 빌드됨 |

### 오버로드할 수 있는 연산자

| 연산자 | 메서드 형태 | 참고 |
|---|---|---|
| `+ - * / %` | `fn (a T) + (b T) T` | 복합 대입이 생성됨 |
| `< ==` | `fn (a T) < (b T) bool` | `> <= >=`와 `!=`가 생성됨 |
| `[]` | `fn (a T) [] (i int) E` | 인덱스 읽기 |
| `[]=` | `fn (mut a T) []= (i int, v E)` | 인덱스 쓰기 |

## 연습 문제

1. 함수 주위에 `@[deprecated: 'use area2']` 래퍼를 작성하고, 호출한 뒤 경고를 읽어 보세요.
2. `$if T is int { ... } $else $if T is f64 { ... }`를 사용해 숫자 `T`에 대해서만 컴파일되는 `fn sum[T](values []T) T`를 작성해 보세요.
3. `$for field in Config.fields`로 빈 문자열을 거부하는 `validate` 메서드를 추가하고, 루프가 출력하는 `@[json: 'name']` 어트리뷰트를 한 필드에 붙여 보세요.

## 다음

[Chapter 13: 형식 검증과 V](ch13-formal-verification.md)
