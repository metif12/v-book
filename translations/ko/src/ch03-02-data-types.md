# 데이터 타입

V는 정적 타입 언어입니다: 모든 값에는 프로그램이 실행되기 전에 컴파일러가 아는
타입이 있습니다. 타입은 변수에 무엇이 들어갈 수 있는지, 연산이 무엇을
의미하는지, 그리고 어떤 실수가 프로덕션이 아니라 컴파일 시점에 잡히는지를
결정합니다.

## 원시 타입

| 타입 | 크기 (바이트) | 범위 또는 의미 |
|---|---|---|
| `i8` | 1 | -128 ~ 127 |
| `i16` | 2 | -32,768 ~ 32,767 |
| `i32` | 4 | -2^31 ~ 2^31-1 |
| `i64` | 8 | -2^63 ~ 2^63-1 |
| `int` | 플랫폼 워드 | 64비트에서 8바이트, 32비트에서 4 |
| `u8` | 1 | 0 ~ 255 |
| `u16` | 2 | 0 ~ 65,535 |
| `u32` | 4 | 0 ~ 2^32-1 |
| `u64` | 8 | 0 ~ 2^64-1 |
| `f32` | 4 | 32비트 부동소수점 |
| `f64` | 8 | 64비트 부동소수점 |
| `bool` | 1 | `true` 또는 `false` |
| `rune` | 4 | 유니코드 코드 포인트 하나 (`u32`) |
| `string` | 헤더 | UTF-8 텍스트 |

128비트 정수를 위한 `i128`과 `u128`도 있습니다.

오래된 V 코드에는 `byte`가 보이지만, 이제 제거되었습니다. `u8`을 쓰세요.

`isize`와 `usize`는 `int`와 `uint`의 옛 이름이며, 현재 V는 이들을
사용하지 않도록 권고합니다. `int`는 대상 플랫폼의 포인터 폭이라는 점을
기억하세요 - 크기가 대상 플랫폼에 따라 달라지면 안 될 때는
`i64`/`i32`(또는 `u64`/`u32`)를 쓰세요.

## 정수

```v
fn main() {
    small := i8(127)
    big := i64(9000000000)
    unsigned := u8(255)
    println('${small} ${big} ${unsigned}')
}
```
```output
127 9000000000 255
```

리터럴만으로는 `int`입니다. 다른 폭이 필요하면 `T(value)`로 변환하세요:

```v
fn main() {
    n := 42
    wide := i64(n)
    narrow := u8(255)
    println('${n} ${wide} ${narrow}')
}
```
```output
42 42 255
```

## 정수 산술

정수 사이의 `/`는 나머지를 버리고, `%`가 그것을 돌려줍니다:

```v
fn main() {
    println(7 / 2)
    println(7 % 2)
}
```
```output
3
1
```

오버플로는 조용히 감싸 돕니다 - 패닉이 없습니다:

```v
fn main() {
    x := i64(9223372036854775807)
    println(x + 1)
}
```
```output
-9223372036854775808
```

`i64`의 최솟값입니다. 커질 수 있는 값으로 산술하기 전에 범위를
확인하세요.

## 부동소수점

`f64`가 기본 부동소수점 타입이고, `f32`는 정밀도를 줄이는 대신 메모리를
절반으로 씁니다.

```v
fn main() {
    pi := 3.14159
    radius := 2.0
    println(pi * radius * radius)
    println(f64(1) / 3)
}
```
```output
12.56636
0.3333333333333333
```

부동소수점은 근사값입니다 - 두 float를 `==`로 비교하지 마세요.

## 불리언

```v
fn main() {
    ready := true
    println(!ready)
    println(ready && false)
    println(ready || false)
}
```
```output
false
false
true
```

`&&`와 `||`는 단축 평가합니다: 왼쪽이 이미 결과를 결정하면 오른쪽은 평가되지
않습니다.

## 문자열

`string`은 UTF-8 바이트 시퀀스입니다. 불변이고, 자신의 길이를 압니다:

```v
fn main() {
    s := 'héllo'
    println(s.len)      // bytes, not characters
    println(s[0])       // 104: indexing gives a byte (u8)
    println(s.runes())  // the code points
}
```
```output
6
104
[`h`, `é`, `l`, `l`, `o`]
```

`é`는 문자 하나지만 바이트 두 개입니다. 그래서 `len`이 6이고 `runes()`가
5개인 것입니다. 문자 단위로 다뤄야 할 때는 `.runes()`를 쓰세요.

문자열은 `+`로 만들고, 변수가 `mut`이면 `+=`로 덧붙입니다:

```v
fn main() {
    name := 'V'
    mut s := 'hello, ' + name
    s += '!'
    println(s)
    println('1 + 1 = ${1 + 1}')
}
```
```output
hello, V!
1 + 1 = 2
```

`${...}` 보간은 작은따옴표 문자열 안에서 동작하고 어떤 표현식이든
실행합니다.

## 룬

`rune`은 유니코드 코드 포인트 하나이며, 백틱으로 씁니다:

```v
fn main() {
    r := `A`
    println(r)
    println(int(r))
}
```
```output
A
65
```

## 변환은 언제나 명시적

V는 절대 몰래 타입을 변환하지 않습니다:

```v ignore
fn main() {
    a := 1
    b := 2.0
    println(a + b) // does not compile: int and f64 do not mix
}
```

의도한 변환을 직접 쓰세요:

```v
fn main() {
    println(int(3.9))   // 3: truncates
    println(f64(7) / 2) // 3.5
    println(u8(200))
}
```
```output
3
3.5
200
```

## 복합 타입

원시 타입은 잎이고, 앞으로의 장들이 컨테이너를 더합니다:
[배열, 맵, 문자열](ch08-collections.md), [struct](ch05-structs.md),
[enum과 sum type](ch06-enums-and-sum-types.md).

```v
fn main() {
    numbers := [1, 2, 3]
    println(numbers)
}
```
```output
[1, 2, 3]
```

## 더 깊이 들어가기: 크기

`sizeof(T)`는 컴파일 시점 상수입니다. 타입의 크기가 메모리나 C와의 대화에
중요할 때 유용합니다:

```v
fn main() {
    println(sizeof(int))
    println(sizeof(i64))
    println(sizeof(bool))
    println(sizeof(rune))
}
```
```output
8
8
1
4
```

`int`는 플랫폼 워드를 따르므로 여기서는 8이고 32비트 빌드에서는 4입니다 -
4라고 가정하지 마세요. `bool`은 1바이트이고, `rune`은 `u32`이므로 4입니다.

## 흔한 실수

| 실수 | 이유 | 해결 |
|---|---|---|
| `int`가 32비트라고 가정 | 플랫폼 워드임 | 정확히 4바이트가 필요하면 `i32` 사용 |
| `'é'.len`을 1로 기대 | `len`은 바이트를 셈 | 문자는 `.runes()` 사용 |
| `1 + 2.0` | 암묵 변환이 없음 | `f64(1) + 2.0` |
| float를 `==`로 비교 | 값이 근사치임 | 허용 오차로 비교 |

## 연습 문제

1. 모든 정수 타입의 크기를 `sizeof`로 출력해 보세요.
2. `2.99`를 `int`로 변환하고 결과를 설명해 보세요.
3. `'naïve'`의 바이트 길이와 룬 개수를 출력해 보세요.

## 다음

[함수](ch03-03-functions.md)
