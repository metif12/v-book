# Struct 정의하기

struct는 관련된 값들을 한 이름 아래 묶습니다. 데이터를 담는 새 타입을 만드는
V의 방식이고, 프로그램 데이터의 대부분이 취하는 모양입니다. 이 페이지는
선언 자체를 다룹니다: 필드, 리터럴, 기본값, 갱신 문법, 그리고 struct가
만들어지거나 배치되는 방식을 바꾸는 속성들.

## 기초

선언은 필드를 `name type`으로 나열합니다:

```v
struct Point {
    x int
    y int
}

fn main() {
    p := Point{x: 1, y: 2}
    println(p)
    println('${p.x}, ${p.y}')
}
```
```output
Point{
    x: 1
    y: 2
}
1, 2
```

리터럴은 위치 기반일 수도 있습니다 - 값이 선언 순서를 따릅니다 - 그리고 빈
리터럴은 생략된 모든 필드를 기본값으로 채웁니다:

```v
struct Point {
    x int
    y int
}

fn main() {
    p := Point{x: 1, y: 2}
    q := Point{3, 4}
    empty := Point{}
    println(p)
    println(q)
    println(empty)
}
```
```output
Point{
    x: 1
    y: 2
}
Point{
    x: 3
    y: 4
}
Point{
    x: 0
    y: 0
}
```

위치 기반 리터럴은 간결하지만, 필드가 재배치되거나 삽입되면 조용히
깨집니다. 두 개보다 많은 필드에는 이름 있는 필드를 쓰세요.

필드는 기본적으로 불변이고, `mut` 변수를 통해서도 마찬가지입니다. 필드에
대입하려면 필드 자체가 `mut:` 아래에(또는 인라인 `mut`으로) 선언되어야 하고,
변수도 `mut`이어야 합니다:

```v
struct Counter {
mut:
    value int
}

fn main() {
    mut c := Counter{value: 1}
    c.value++
    println(c.value)
}
```
```output
2
```

## 기본값

필드 기본값은 선언에 쓰이며, 리터럴이 그 필드를 설정하지 않을 때마다
적용됩니다:

```v
struct Options {
mut:
    verbose bool   = true
    retries int    = 3
    label   string = 'default'
}

fn main() {
    o := Options{}
    println('${o.verbose} ${o.retries} ${o.label}')
    custom := Options{
        retries: 0
        label:   'custom'
    }
    println('${custom.verbose} ${custom.retries} ${custom.label}')
}
```
```output
true 3 default
true 0 custom
```

기본값이 없으면 필드는 그 타입의 영값을 받습니다: `0`, `false`, `''`,
`[]int{}` 등등. 그래서 `Point{}`가 아무 필드도 지정하지 않는데도
컴파일되는 것입니다.

## 필수 필드

`@[required]`는 그 편의를 없앱니다: 필드는 모든 리터럴에서 설정되어야
합니다.

```v ignore
struct Request {
    id int @[required]
}

fn main() {
    r := Request{} // error: field `Request.id` must be initialized
}
```

```v
struct Request {
    id int @[required]
}

fn main() {
    r := Request{id: 1}
    println(r)
}
```
```output
Request{
    id: 1
}
```

## 중첩 리터럴

필드의 타입이 또 다른 struct라면 또 다른 리터럴로 채웁니다. 안쪽 필드
이름은 왼쪽에, 값은 오른쪽에 씁니다:

```v
struct Notes {
    count int
}

struct User {
    name  string
    notes Notes
}

fn main() {
    u := User{
        name:  'Ada'
        notes: Notes{
            count: 12
        }
    }
    println('${u.name} has ${u.notes.count} notes')
}
```
```output
Ada has 12 notes
```

`v fmt`가 리터럴의 필드 이름을 정렬하므로, 예제에서 콜론이 한 열에
맞춰져 있습니다.

## Struct 갱신 문법

`...u`는 `u`의 모든 필드를 새 리터럴로 복사하고, 그 뒤에 나열된 필드가
바꾸고 싶은 것을 덮어씁니다:

```v
struct User {
    name string
    age  int
}

fn birthday(u User) User {
    return User{
        ...u
        age: u.age + 1
    }
}

fn main() {
    u := User{name: 'Ada', age: 36}
    older := birthday(u)
    println(older)
}
```
```output
User{
    name: 'Ada'
    age: 37
}
```

이것이 선택적 생성자 인자를 대신하는 V의 방법입니다: 원본 struct가 지루한
필드를 채우고, 호출 지점은 바뀌는 것만 이름 짓습니다.

## 마지막 struct 인자

`@[params]`로 표시된 struct는 이름과 중괄호를 생략한 마지막 리터럴로 넘길 수
있습니다:

```v
@[params]
struct ButtonConfig {
    text  string
    width int = 70
}

fn make_button(c ButtonConfig) string {
    return '${c.text}:${c.width}'
}

fn main() {
    println(make_button(text: 'OK', width: 100))
    println(make_button())
}
```
```output
OK:100
:70
```

`@[params]`가 없으면 마지막 호출은 필드를 적어도 하나 필요로 했을 것입니다:
`make_button(text: '')`. 이렇게 V는 언어에 인자를 추가하지 않고도 이름 있는
선택적 인자를 얻습니다.

## 참조 리터럴과 익명 struct

`&T{...}`는 struct 값을 만들고 그것에 대한 참조를 내놓습니다; 필드 접근은
똑같이 보입니다:

```v
struct Point {
    x int
    y int
}

fn main() {
    p := &Point{x: 10, y: 20}
    println(p.x)
    println(typeof(p).name)
}
```
```output
10
&Point
```

struct는 한 번만 쓰일 때, 예를 들어 매개변수나 필드 타입으로 쓸 때는 이름이
필요 없습니다:

```v
fn describe(p struct {
    x int
    y int
}) string {
    return '(${p.x}, ${p.y})'
}

fn main() {
    p := struct {
        x int
        y int
    }{
        x: 3
        y: 4
    }
    println(describe(p))
}
```
```output
(3, 4)
```

일회성 모양에는 편리합니다. 모양이 재사용되는 순간 이름을 주세요.

## 다음

[메서드](ch05-02-methods.md)
