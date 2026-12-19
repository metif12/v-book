# Type Parameters

V에는 제약 문법이 없습니다: `fn sum[T: int]`는 문법 에러입니다. 대신 `T`는
그것을 구체화하는 타입들이 지원하는 것을 무엇이든 할 수 있습니다:

- 연산자: `>`는 `int`, `f64`, `string`에 동작하므로 `max[T]`는 그들에
  동작합니다. `>`가 없는 struct는 구체화 시점에 실패합니다.
- 메서드: 제네릭 함수는 호출되는 모든 타입이 그것을 가지고 있다면 `T`의
  메서드를 호출할 수 있습니다:

```v
struct User {
    name string
}

fn (u User) hello() string {
    return 'hi ${u.name}'
}

fn greet[T](x T) string {
    return x.hello()
}

fn main() {
    println(greet(User{name: 'V'}))
}
```
```output
hi V
```

- 변환과 리플렉션: `T(0)`은 리터럴을 변환하고(숫자 타입의 경우), `T.name`은
  컴파일 시점의 타입 이름입니다:

```v
fn sum[T](items []T) T {
    mut total := T(0)
    for item in items {
        total += item
    }
    return total
}

fn describe[T](x T) string {
    return '${T.name}: ${x}'
}

fn main() {
    println(sum([1, 2, 3]))
    println(sum([1.0, 2.0, 3.0]))
    println(describe(1))
    println(describe('hi'))
}
```
```output
6
6.0
int: 1
string: hi
```

- 컴파일 시점 분기: `$if T is int`는 구체화마다 해석됩니다:

```v
fn kind[T](x T) string {
    $if T is int {
        return 'int ${x}'
    } $else $if T is string {
        return 'string ${x}'
    } $else {
        return 'other'
    }
}

fn main() {
    println(kind(1))
    println(kind('hi'))
    println(kind(1.5))
}
```
```output
int 1
string hi
other
```
