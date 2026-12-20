# 제어 흐름

프로그램은 결정하고 반복합니다. V에는 이를 위한 세 가지 도구가 있습니다:
`if`, `for`, `match` (match는
[Enum과 Sum Type](ch06-enums-and-sum-types.md)에 별도 페이지가 있습니다).

## If

조건은 `bool`이어야 하고, 중괄호는 항상 필요하며, C 계열 언어의 괄호는
선택 사항입니다:

```v
fn main() {
    age := 25
    if age >= 18 {
        println('Adult')
    } else if age >= 13 {
        println('Teenager')
    } else {
        println('Minor')
    }
}
```
```output
Adult
```

참 같은 값(truthiness)이라는 개념이 없습니다: `if 1 {`나 `if 'text' {`는
컴파일되지 않습니다. 명시적으로 비교하세요 - `if items.len {` 대신
`if items.len > 0 {`.

## 표현식으로서의 If

`if`는 값을 만들어 내므로, 변수를 초기화하거나 다른 식 안에 들어갈 수
있습니다:

```v
fn main() {
    age := 25
    category := if age >= 18 { 'adult' } else { 'minor' }
    println(category)
    println(if age % 2 == 0 { 'even' } else { 'odd' })
}
```
```output
adult
odd
```

두 분기 모두 같은 타입을 만들어야 합니다.

## For

V의 루프 키워드는 `for` 하나이며, 여러 모양이 있습니다:

| 모양 | 반복 대상 |
|---|---|
| `for {}` | 영원히 - `break`로 빠져나옴 |
| `for i := 0; i < n; i++ {}` | C 스타일 카운터 |
| `for i in 0 .. n {}` | 범위, `n`은 제외 |
| `for x in arr {}` | 배열 값 |
| `for i, x in arr {}` | 배열 인덱스와 값 |
| `for k, v in m {}` | 맵 키와 값 |

```v
fn main() {
    for i in 0 .. 3 {
        println(i)
    }
    fruits := ['apple', 'banana']
    for i, fruit in fruits {
        println('${i}: ${fruit}')
    }
    m := {'a': 1}
    for k, v in m {
        println('${k}=${v}')
    }
}
```
```output
0
1
2
0: apple
1: banana
a=1
```

`0 .. 3`은 `0, 1, 2`입니다: 상한은 포함되지 않습니다.

직접 제어하는 카운터가 필요할 때는 C 스타일 형태를 씁니다:

```v
fn main() {
    for i := 0; i < 3; i++ {
        println(i)
    }
}
```
```output
0
1
2
```

## Break와 continue

`break`는 루프를 빠져나가고, `continue`는 다음 반복으로 건너뜁니다:

```v
fn main() {
    nums := [1, 2, 3, 4, 5]
    mut total := 0
    for n in nums {
        if n == 4 {
            break
        }
        if n % 2 == 0 {
            continue
        }
        total += n
    }
    println(total)
}
```
```output
4
```

1과 3을 더한 뒤 4에서 멈춥니다: 합계는 4입니다.

`break`가 있는 무한 루프는 "될 때까지 반복"을 쓰는 정상적인 방법입니다:

```v
fn main() {
    mut guard := 0
    for {
        guard++
        if guard == 2 {
            break
        }
    }
    println(guard)
}
```
```output
2
```

## Match

`match`는 값으로 분기를 고르고, enum에 대해서는 빠짐없음을 검사합니다:

```v
fn main() {
    color := 'blue'
    match color {
        'red' { println('Red!') }
        'blue' { println('Blue!') }
        else { println('Other color') }
    }
}
```
```output
Blue!
```

패턴에서의 범위, 타입, sum type은
[패턴 매칭](ch06-03-pattern-matching.md)을 참조하세요.

## `in` 연산자

`in`은 배열 포함 여부나 맵 키 존재 여부를 검사합니다:

```v
fn main() {
    x := 3
    println(x in [1, 2, 3])
    ages := {'ada': 36}
    println('ada' in ages)
    println('bob' in ages)
}
```
```output
true
true
false
```

## 더 깊이 들어가기

- `a > b`인 범위 `a .. b`는 0번 실행됩니다. 그래서 `n == 0`일 때도
  `for i in 0 .. n`은 안전합니다.
- 맵 반복 순서는 보장되지 않습니다. 순서가 중요하다면 키를 정렬하세요.
- `for x in arr`은 각 원소를 `x`로 복사합니다. 배열 자체를 바꾸려면 인덱스로
  접근하거나(`for i in 0 .. arr.len { ... arr[i] ... }`) `mut` 원소 형태를
  쓰세요 - 자세한 내용은 [컬렉션](ch08-collections.md)에 있습니다.

## 흔한 실수

| 실수 | 이유 | 해결 |
|---|---|---|
| 숫자로 `if x {` | V에는 truthiness가 없음 | `if x != 0 {` |
| `if x = 1 {` | `=`는 대입, 조건에는 bool이 필요 | `if x == 1 {` |
| `0 .. 5`가 5를 포함한다고 기대 | 끝은 제외됨 | `0 .. 6` 사용 |
| 맵 순서에 의존 | 반복 순서가 바뀔 수 있음 | 키 정렬 |

## 연습 문제

1. 범위 루프로 0부터 20까지의 짝수를 출력해 보세요.
2. `break`를 사용해 배열에서 7로 나누어 떨어지는 첫 숫자를 찾아 보세요.
3. C 스타일 루프를 범위 루프로 다시 쓰고, C 스타일 형태가 여전히 필요한 때를 설명해 보세요.

## 다음

[변수와 타입](ch03-06-by-example-variables-and-types.md)
