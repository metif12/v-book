# Chapter 13: 함수형 기능

V는 함수형 언어가 아니지만, 코드를 짧게 만드는 부분들은 빌려 왔습니다: 함수는 값이고, 다른 함수에 넘길 수 있으며, 자신이 작성된 스코프의 변수를 실을 수 있습니다.

## 함수는 값이다

함수 타입은 시그니처처럼 씁니다 - `fn (int) int`는 "`int`를 받아 `int`를 반환하는 함수"입니다:

```v
fn double(x int) int {
    return x * 2
}

fn apply(f fn (int) int, x int) int {
    return f(x)
}

fn main() {
    println(apply(double, 21))
}
```
```output
42
```

## 익명 함수

함수 리터럴에는 이름이 없습니다:

```v
fn main() {
    add := fn (a int, b int) int {
        return a + b
    }
    println(add(2, 3))
}
```
```output
5
```

## 클로저는 복사를 캡처한다

클로저는 바깥의 변수를 사용하는 함수입니다. V는 그 변수들을 `fn` 뒤 대괄호에 나열하라고 요구합니다:

```v
fn main() {
    mut count := 0
    inc := fn [mut count] () int {
        count++
        return count
    }
    println(inc())
    println(inc())
    println(count)
}
```
```output
1
2
0
```

캡처는 **복사**입니다. `inc`는 자기 자신의 `count`를 소유하고 그것을 증가시키므로 1과 2를 출력합니다 - 반면 `main`의 `count`는 여전히 0입니다. 캡처는 상태를 거꾸로 공유하지 않습니다.

반환된 클로저는 캡처한 복사를 살려 둡니다:

```v
fn make(start int) fn () int {
    mut n := start
    return fn [mut n] () int {
        n++
        return n
    }
}

fn main() {
    c := make(10)
    println(c())
    println(c())
}
```
```output
11
12
```

## 배열 메서드

배열은 함수를 받아들여, 원래 루프로 썼을 대부분을 덮습니다:

```v
fn main() {
    nums := [1, 2, 3, 4, 5]
    doubled := nums.map(fn (x int) int {
        return x * 2
    })
    println(doubled)
    evens := nums.filter(fn (x int) bool {
        return x % 2 == 0
    })
    println(evens)
    println(nums.any(fn (x int) bool {
        return x > 4
    }))
    println(nums.all(fn (x int) bool {
        return x > 0
    }))
}
```
```output
[2, 4, 6, 8, 10]
[2, 4]
true
true
```

## 비교자로 정렬하기

`sort()`는 비교 가능한 원소를 정렬하고, `sort_with_compare`는 여러분이 결정하게 합니다. 비교자는 포인터를 받아 음수, 0, 양수를 반환합니다:

```v
fn main() {
    mut nums := [3, 1, 2]
    nums.sort()
    println(nums)
    nums.sort_with_compare(fn (a &int, b &int) int {
        return *b - *a
    })
    println(nums)
}
```
```output
[1, 2, 3]
[3, 2, 1]
```

## 더 깊이 들어가기

- 배열에는 `reduce`가 없습니다 - 루프나 직접 만든 헬퍼를 쓰세요.
- 캡처 목록은 필수입니다: 바깥 변수를 나열하지 않고 쓰면 컴파일 에러입니다.
- 캡처는 복사이므로, 상태를 공유하려면 참조 같은 것(배열이나 맵)을 캡처하거나 메서드를 가진 struct를 쓰세요.
- 함수 타입은 매개변수, struct 필드, 반환 타입으로 동작합니다 - 콜백이 그렇게 만들어집니다.
- 클로저의 캡처된 값은 클로저 자신만큼 오래 삽니다, 그것을 만든 함수가 반환된 뒤에도.

## 흔한 실수

| 실수 | 무슨 일이 일어나는가 | 해결 |
|---|---|---|
| 바깥 변수를 나열하지 않고 사용 | 컴파일 에러: 상속 변수로 명시적으로 나열해야 함 | `fn [x] () { ... }` 작성 |
| 캡처가 다시 써 주기를 기대 | 바깥 변수는 그대로 | 값을 반환하거나 공유 컨테이너를 캡처 |
| `nums.reduce(...)` 호출 | 알 수 없는 함수 | 루프 사용 |
| 비교자가 `&int` 대신 `int`를 받음 | 타입 불일치 | `fn (a &int, b &int) int` 사용 |

## 레퍼런스

| 형태 | 의미 |
|---|---|
| `fn (int) int` | 함수 타입 |
| `fn (x int) int { ... }` | 익명 함수 |
| `fn [x, mut y] () { ... }` | 캡처가 있는 클로저 |
| `arr.map(fn (x T) U { ... })` | 각 원소 변환 |
| `arr.filter(fn (x T) bool { ... })` | 맞는 원소 유지 |
| `arr.any(...)` / `arr.all(...)` | 하나라도 / 모두 맞는가 |
| `arr.sort_with_compare(fn (a &T, b &T) int)` | 커스텀 정렬 |

## 연습 문제

1. `f`를 배열 위에 매핑하는 `fn apply_all(xs []int, f fn (int) int) []int`를 작성해 보세요.
2. 카운터 클로저를 만들고 바깥 변수가 바뀌지 않는 이유를 설명해 보세요.
3. `sort_with_compare`로 문자열 배열을 길이순으로 정렬해 보세요.

## 다음

[Chapter 14: 동시성](ch14-concurrency.md)
