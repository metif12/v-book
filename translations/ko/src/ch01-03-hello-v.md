# Hello, V!

조금 더 흥미로운 프로그램:

```v
fn main() {
    name := 'V'
    println('Hello, ${name}!')
    println('${name} is a great language.')
}
```
```output
Hello, V!
V is a great language.
```

`hello.v`로 저장하고 실행하세요:

```bash
v run hello.v
```

```text
Hello, V!
V is a great language.
```

## 문자열 보간

작은따옴표 문자열 안의 `${expr}`는 표현식을 평가하고 그 결과를 텍스트로
변환합니다:

```v
fn main() {
    a := 42
    b := 3.14
    println('a = ${a}, b = ${b}')
    println('a + 10 = ${a + 10}')
}
```
```output
a = 42, b = 3.14
a + 10 = 52
```

이름뿐 아니라 산술, 함수 호출, 필드 접근 등 어떤 표현식도 됩니다.

단순한 변수라면 중괄호를 생략할 수 있습니다:

```v
fn main() {
    name := 'V'
    println('Hello, $name!')
    println('Hello, ${name.to_upper()}!')
}
```
```output
Hello, $name!
Hello, V!
```

`$name`은 `${name}`의 축약형입니다. 그보다 복잡한 것은 중괄호가 필요합니다.

## 보간은 변환하고, `+`는 변환하지 않는다

`+`는 양쪽이 같은 타입이어야 하므로 숫자를 문자열에 붙일 수 없습니다:

```v ignore
fn main() {
    n := 1
    println('n = ' + n) // does not compile: string + int
}
```

해결책은 보간입니다 - 무엇이든 변환합니다:

```v
fn main() {
    n := 1
    println('n = ${n}')
}
```
```output
n = 1
```

## 변수

`:=`는 변수를 선언하고 초기화합니다. 타입은 추론됩니다:

```v
fn main() {
    name := 'V'
    version := 0.5
    is_awesome := true
    println('${name} v${version} is awesome: ${is_awesome}')
}
```
```output
V v0.5 is awesome: true
```

변수는 기본적으로 불변입니다 - `mut`에 대해서는
[변수와 가변성](ch03-01-variables.md)을 참조하세요.

## 보간은 `str()`을 호출한다

struct의 경우 `${value}`는 `str()` 메서드가 있으면 그것을 사용합니다:

```v
struct Point {
    x int
    y int
}

fn (p Point) str() string {
    return '(${p.x}, ${p.y})'
}

fn main() {
    p := Point{x: 1, y: 2}
    println('point: ${p}')
}
```
```output
point: (1, 2)
```

이렇게 커스텀 타입이 보기 좋게 자신을 출력합니다 - [메서드](ch05-02-methods.md)를
참조하세요.

## 다음

[Chapter 2: 프로젝트 구성하기](ch02-building-a-project.md)
