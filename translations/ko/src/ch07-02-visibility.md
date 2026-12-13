# 가시성

모듈은 경계이고, 가시성은 무엇이 그 경계를 넘는지 결정합니다. V는 기본적으로
모든 것을 숨깁니다: 선언은 `pub`으로 표시하기 전까지 자기 모듈 안에서만 쓸
수 있습니다. 이 기본값은 의도된 것입니다 - 작성자가 열지 않는 한 모듈의
표면은 작게 유지됩니다 - 그리고 컴파일러가 모든 사용 지점에서 그것을
강제합니다.

## 기초

작은 라이브러리 모듈과 그것을 임포트하는 프로그램으로 시작해 봅시다:

```v ignore
// lib/lib.v
module lib

pub const version = '1.0'

pub fn answer() int {
    return helper()
}

fn helper() int {
    return 42
}
```

```v ignore
// main.v
import lib

fn main() {
    println(lib.answer())   // OK: answer is pub
    println(lib.version)    // OK: version is pub
    // println(lib.helper()) // error: function `lib.helper` is private
}
```

`helper`는 여전히 실행됩니다 - `answer`가 모듈 안에서 그것을 호출합니다 -
하지만 `lib` 바깥의 코드는 그 이름을 쓸 수 없습니다.

### 타입에도 가시성이 있다

```v ignore
// lib/lib.v
module lib

pub struct User {
pub:
    name string
}

struct Session {
    token string
}

pub enum Role {
    admin
    guest
}

enum Secret {
    one
}
```

`main`에서 `lib.User`와 `lib.Role`은 쓸 수 있고, `lib.Session`과
`lib.Secret`은 그렇지 않습니다:

```v ignore
import lib

fn main() {
    u := lib.User{name: 'Ada'}
    println(u.name)
    println(lib.Role.admin)
    // s := lib.Session{}  // error: struct `lib.Session` was declared as private
    // println(lib.Secret.one) // error: enum `lib.Secret` is private
}
```

### 메서드

메서드는 리시버를 가진 함수이므로, 다른 것처럼 `pub`을 받습니다:

```v ignore
module lib

pub struct Counter {
mut:
    n int
}

pub fn (mut c Counter) inc() {
    c.n++
}

fn (c Counter) reset() {
    // private: only lib can call this
}
```

다른 모듈에서 `inc`는 호출할 수 있고 `reset`은 아닙니다
(`method 'lib.Counter.reset' is private`).

### 필드

struct 필드는 struct와 무관하게 자체 가시성을 가집니다. 수정자는 섹션
헤더이거나 인라인 접두사입니다:

```v
struct Account {
mut:
    balance int
pub:
    owner string
pub mut:
    note string
}

fn main() {
    mut a := Account{
        balance: 10
        owner:   'Ada'
        note:    'first'
    }
    a.balance += 5
    a.note = 'second'
    println('${a.owner} ${a.balance} ${a.note}')
}
```
```output
Ada 15 second
```

소유 모듈 안에서는 모든 필드에 닿을 수 있습니다. 다른 모듈에서는 같은
struct가 아주 다르게 읽힙니다:

| 필드 수정자 | 같은 모듈 | 다른 모듈 |
|---|---|---|
| (없음) | 읽기 + 쓰기 | 접근 불가 |
| `mut` | 읽기 + 쓰기 | 접근 불가 |
| `pub` | 읽기 + 쓰기 | 읽기 |
| `pub mut` | 읽기 + 쓰기 | 읽기 + 쓰기 |

두 행이 사람들을 놀라게 합니다:

- `pub`은 공개지만 모듈 밖에서는 **읽기 전용**입니다. 대입하면
  `field 'b' of struct 'lib.Mixed' is immutable`로 실패합니다.
- `pub mut`은 공개이면서 모듈 밖에서도 **쓸 수 있습니다**. "부모 모듈에서만
  가변"인 것이 아닙니다.

struct 리터럴도 같은 규칙을 따릅니다. 다른 모듈에서 `pub`과 `pub mut` 필드는
설정할 수 있지만, 비공개 필드를 이름으로 지정하면
`cannot access private field 'a' on 'lib.Mixed'`로 실패합니다.

## 더 깊이 들어가기

- **가시성은 파일이 아니라 모듈 단위입니다.** `lib/`의 두 파일은 접근 권한을
  공유합니다. `lib.v`의 비공개 함수는 같은 디렉터리의 `other.v`에서 호출할
  수 있습니다.
- **`v doc`이 API 뷰입니다.** `v doc lib`은 내보낸 선언만 출력합니다: 공개
  상수, 함수, 타입, 필드, 메서드. 그 출력에 무언가 없다면 다른 모듈은
  그것을 쓸 수 없습니다.
- **에러는 모듈 경로를 이름 짓습니다.** 메시지는
  `function 'modC.lib.priv_fn' is private`처럼 전체 경로를 포함하므로,
  정확하지만 장황합니다.
- **타입의 `pub`은 그 필드의 `pub`과 별개입니다.** 비공개 필드를 가진 공개
  struct는 정상입니다: 호출자가 그것을 들고 넘길 수는 있지만, 숨은 상태를
  읽거나 쓰는 것은 여러분의 모듈뿐입니다.
- **타입 별칭은 투명합니다.** 0.5.3에서 내보내지 않은
  `type Alias = string`은 다른 모듈에서도 여전히 해석됩니다. 별칭이 기반
  타입으로 대체되기 때문입니다. 그래도 `pub`으로 표시하세요: `v doc`은
  비공개 별칭을 생략하므로, 문서화된 API의 일부가 아닙니다.
- **`pub mut` 필드보다 메서드를 선호하세요.** 공개 가변 필드는 어떤
  임포터든 불변식을 깨게 합니다. 비공개 필드와 `pub fn` 메서드는 검사를 한
  곳에 모읍니다.

## 흔한 실수

| 실수 | 무슨 일이 일어나는가 | 해결 |
|---|---|---|
| 다른 모듈에서 비공개 함수 호출 | `function 'lib.priv_fn' is private` | `pub` 표시, 또는 공개 래퍼 노출 |
| 비공개 상수 읽기 | `constant 'lib.priv_c' is private` | `pub` 추가 |
| 비공개 struct 사용 | `struct 'lib.PrivStruct' was declared as private to module 'lib'` | `pub struct`로 선언 |
| 비공개 필드 읽기 | `field 'lib.Mixed.a' is not public` | 필드를 `pub`으로 표시 |
| `pub` 필드에 쓰기 | `field 'b' of struct 'lib.Mixed' is immutable` | `pub mut` 또는 setter 메서드 사용 |
| `mut`이 필드를 내보낸다 기대 | 다른 모듈은 여전히 볼 수 없음 | `pub mut` 사용 |
| 리터럴에서 비공개 필드 지정 | `cannot access private field 'a' on 'lib.Mixed'` | 생성자 함수 사용 |
| 비공개 메서드 호출 | `method 'lib.PubStruct.priv_method' is private` | 메서드에 `pub` 추가 |

## 레퍼런스

| 선언 | 모듈 밖에서 보이는가? |
|---|---|
| `fn f()` | 아니오 |
| `pub fn f()` | 예 |
| `const c = 1` | 아니오 |
| `pub const c = 1` | 예 |
| `struct S {}` | 아니오 |
| `pub struct S {}` | 예 |
| `enum E {}` / `pub enum E {}` | 아니오 / 예 |
| `type A = int` / `pub type A = int` | 별칭은 어느 쪽이든 해석됨; `pub`은 문서화 용도 |
| `fn (s S) m()` | 아니오 |
| `pub fn (s S) m()` | 예 |

## 연습 문제

1. 비공개 `balance` 필드와 공개 `balance()`, `deposit()` 메서드를 가진
   `bank` 모듈을 만들어 보세요. `main`에서 잔액을 바꾸려 해 보고 에러를
   읽어 보세요.
2. 같은 struct에 `pub` 필드와 `pub mut` 필드를 추가해 보세요. 다른 모듈에서
   어느 것에 대입할 수 있고 어느 것은 안 되는지 알아내 보세요.
3. 모듈에 `v doc`을 실행하고 출력을 소스와 비교해 보세요. 어떤 선언이
   사라졌나요?

## 다음

[VPM](ch07-03-vpm.md)
