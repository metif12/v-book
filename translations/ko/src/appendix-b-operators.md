# 부록 B: 연산자

V는 C 계열 언어에서 기대하는 연산자 집합을 가지며, 몇 가지 자체 규칙이 있습니다: 연산은 타입을 암묵적으로 변환하지 않고, `&&`/`||`는 단축 평가합니다.

## 산술

```v
fn main() {
    println(1 + 2 * 3)
    println(7 / 2)
    println(7 % 2)
    println(2 ** 10)
}
```
```output
7
3
1
1024
```

| 연산자 | 의미 |
|---|---|
| `+` | 덧셈 (문자열 연결에도 사용) |
| `-` | 뺄셈 |
| `*` | 곱셈 |
| `/` | 나눗셈 - 정수에서는 소수부를 버림 |
| `%` | 나머지 (모듈로) |
| `**` | 거듭제곱 (0.5.x의 새로운 기능) |

피연산자는 같은 타입이어야 합니다: `1 + 2.0`은 컴파일되지 않습니다. 명시적으로 변환하세요 (`f64(1) + 2.0`).

## 문자열

```v
fn main() {
    name := 'V'
    mut s := 'Hello, ' + name
    s += '!'
    println(s)
}
```
```output
Hello, V!
```

`+`는 문자열을 연결하고, `+=`는 덧붙입니다. 문자열 반복 연산자는 없습니다.

## 비교

| 연산자 | 의미 |
|---|---|
| `==` | 같음 |
| `!=` | 같지 않음 |
| `<` | 미만 |
| `>` | 초과 |
| `<=` | 이하 |
| `>=` | 이상 |

비교는 `bool`을 반환하고, 같은 타입의 비교 가능한 피연산자를 요구합니다.

## 논리

```v
fn boom() bool {
    println('boom')
    return true
}

fn main() {
    println(1 < 2)
    println(1 == 2)
    println(false && boom())
    println(true || boom())
}
```
```output
true
false
false
true
```

| 연산자 | 의미 |
|---|---|
| `&&` | 논리 AND |
| `\|\|` | 논리 OR |
| `!` | 논리 NOT |

`boom()`은 한 번도 실행되지 않습니다: 왼쪽 피연산자가 이미 결과를 결정하기 때문입니다. 그것이 단축 평가입니다.

## 비트

```v
fn main() {
    println(10 & 6)
    println(10 | 6)
    println(10 ^ 6)
    println(~10)
    println(1 << 4)
    println(16 >> 2)
}
```
```output
2
14
12
-11
16
4
```

| 연산자 | 의미 |
|---|---|
| `&` | 비트 AND |
| `\|` | 비트 OR |
| `^` | 비트 XOR |
| `~` | 비트 NOT |
| `<<` | 왼쪽 시프트 |
| `>>` | 오른쪽 시프트 |

이들은 정수 타입에 동작합니다.

## 대입

```v
fn main() {
    mut x := 10
    x += 5
    x -= 3
    x *= 2
    x /= 4
    x %= 4
    println(x)
    mut bits := 12
    bits &= 10
    bits |= 1
    bits ^= 15
    bits <<= 2
    bits >>= 1
    println(bits)
}
```
```output
2
12
```

| 연산자 | 의미 |
|---|---|
| `=` | 이미 있는 변수에 대입 |
| `:=` | 선언과 초기화 |
| `+=` `-=` `*=` `/=` `%=` | 산술 후 대입 |
| `&=` `\|=` `^=` `<<=` `>>=` | 비트 후 대입 |

## 증가와 감소

`++`와 `--`는 표현식이 아니라 문장입니다:

```v
fn main() {
    mut i := 0
    i++
    i++
    i--
    println(i)
}
```
```output
1
```

## 포함 여부와 범위

```v
fn main() {
    println(3 in [1, 2, 3])
    println('a' in {'a': 1})
    for i in 0 .. 3 {
        println(i)
    }
}
```
```output
true
true
0
1
2
```

| 연산자 | 의미 |
|---|---|
| `in` | 배열 또는 맵에서의 포함 여부 |
| `is` | 타입 검사 (인터페이스와 sum type) |
| `..` | 범위, 상한 제외 |

## 실제 우선순위

의심스러우면 괄호를 추가하세요. 아래 표현식들은 V가 실제로 어떻게 묶는지 보여 줍니다 - 출력된 값이 답입니다:

```v
fn main() {
    println(1 + 2 * 3)
    println(1 << 2 + 1)
    println(1 & 3 == 3)
    println(true || false && false)
}
```
```output
7
5
false
true
```

## 연산자가 아닌 것

V에는 삼항 `? :`가 없습니다 - 대신 `if` 표현식을 쓰세요:

```v
fn main() {
    n := 5
    println(if n % 2 == 0 { 'even' } else { 'odd' })
}
```
```output
odd
```

`&` (주소)와 `*` (역참조)는 [참조](ch04-04-references.md)에서 다룹니다.

## 다음

[부록 C: V 문법 레퍼런스](appendix-c-syntax-reference.md)
