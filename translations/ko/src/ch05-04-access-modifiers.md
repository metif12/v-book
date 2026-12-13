# 접근 제어자

V는 기본적으로 모든 것을 숨깁니다. 공유하려는 것만 정확히 열며, 두
수준에서 그렇게 합니다: 선언 전체, 그리고 개별 struct 필드.

## 선언은 모듈에 비공개다

함수, struct, enum, 상수, 타입은 `pub`으로 표시되지 않는 한 자기 모듈
안에서만 보입니다:

```v ignore
module math

fn helper() int {          // private: math only
    return 42
}

pub fn answer() int {      // public: importers can call it
    return helper()
}
```

공개 함수는 비공개 타입을 반환할 수 있습니다: 호출자는 타입 이름을 몰라도
값과 그 공개 필드를 쓸 수 있습니다. 모듈이 어떻게 배치되는지는
[모듈 시스템](ch07-01-module-system.md)을 참조하세요.

## Struct 필드: 다섯 가지 선택

struct 필드는 기본적으로 비공개이고 불변입니다. `pub`과 `mut`이 그것을
바꾸며, 섹션 헤더로 또는 필드 하나 앞에 인라인으로 씁니다:

```v
struct Foo {
    a int // private immutable (default)
mut:
    b int // private mutable
    c int // several fields can share one section
pub:
    d int // public immutable (readonly)
pub mut:
    e int // public and mutable
}
```

인라인 수정자는 선언 순서를 유지합니다:

```v
struct Record {
    a         int
    mut b     int
    pub c     int
    pub mut d int
}
```

인라인 수정자는 그 필드(또는 쉼표로 구분된 그룹)에만 적용됩니다; 뒤따르는
필드는 섹션의 규칙으로 돌아갑니다.

## 각 조합이 허용하는 것

| 필드 수정자 | 같은 모듈 | 다른 모듈 |
|---|---|---|
| (없음) | 읽기 | 접근 불가 |
| `mut` | 읽기 + 쓰기 | 접근 불가 |
| `pub` | 읽기 | 읽기 |
| `pub mut` | 읽기 + 쓰기 | 읽기 + 쓰기 |
| `__global` | 읽기 + 쓰기 | 읽기 + 쓰기 |

필드는 `mut`이거나 `pub mut`(또는 `__global`)일 때만 쓸 수 있습니다:
*변수*를 `mut`으로 선언하는 것만으로는 충분하지 않습니다. `pub`만으로는
어디서나 읽기 전용이고, 자기 모듈 안에서도 그렇습니다.

`__global`은 일부러 못생겼습니다 - 전역에 가까운 탈출구이며 권장되지
않습니다.

## 예제 하나

아래는 전부 한 모듈이므로 모든 필드에 도달할 수 있습니다:

```v
struct User {
    name string
pub:
    age int
pub mut:
    email string
}

fn main() {
    mut u := User{name: 'Alice', age: 30, email: 'a@example.com'}
    u.email = 'b@example.com' // writable here: same module
    println('${u.name} ${u.age} ${u.email}')
}
```
```output
Alice 30 b@example.com
```

다른 모듈에서는 같은 struct를 다르게 읽습니다:

```v ignore
import app

fn main() {
    mut u := app.User{name: 'Alice', age: 30, email: 'a@example.com'}
    println(u.age)   // OK: pub
    println(u.email) // OK: pub mut is readable outside
    u.email = 'x'    // OK: pub mut is also writable outside
    // println(u.name) // error: private field
}
```

## 메서드에도 가시성이 있다

메서드는 다른 함수처럼 `pub`입니다:

```v
struct Account {
mut:
    balance int
}

pub fn (a Account) balance() int {
    return a.balance
}

fn (mut a Account) deposit(n int) {
    a.balance += n
}

fn main() {
    mut a := Account{}
    a.deposit(10)
    println(a.balance())
}
```
```output
10
```

## 더 깊이 들어가기

- 가시성은 파일이 아니라 모듈 단위로 검사됩니다: 같은 모듈의 두 파일은 접근 권한을 공유합니다.
- struct의 `pub`은 그 필드의 `pub`과 별개입니다 - 공개 struct도 비공개 필드를 가질 수 있습니다.
- 비공개 필드도 모듈 안에서는 struct 리터럴로 초기화할 수 있습니다; 밖에서는 리터럴이 그 이름을 지정할 수 없습니다.
- 최근 V는 인라인 필드 수정자(`pub mut d int`)도 허용하며, vfmt가 그것을 유지합니다.

## 흔한 실수

| 실수 | 이유 | 해결 |
|---|---|---|
| 다른 모듈에서 `u.name` | 비공개 필드는 모듈 전용 | 공개 메서드 추가 |
| struct는 `pub`, 필드는 아님 | 필드는 자체 가시성을 가짐 | 필드도 표시 |
| `mut`이 필드를 내보낸다 기대 | `mut`은 모듈 비공개 | `pub mut` 사용 |
| `pub` 필드에 쓰기 | `pub`은 어디서나 읽기 전용 | `pub mut` 사용 |

## 연습 문제

1. 잔액이 비공개이고 `pub` 메서드 `balance()`와 `deposit()`을 가진 `BankAccount`를 정의해 보세요.
2. struct의 `pub`이 무엇을 노출하고 무엇을 노출하지 않는지 설명해 보세요.
3. `__global`은 왜 그렇게 쓰여 있나요?

## 다음

[Chapter 6: Enum과 Sum Type](ch06-enums-and-sum-types.md)
