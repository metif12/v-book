# 배열

배열은 V의 일꾼 컬렉션입니다. 배열은 한 타입의 값들이 연속으로 늘어선,
자랄 수 있는 시퀀스이며 `[]T`로 씁니다 - 프로그램의 거의 모든 목록에 쓰게 될
타입입니다. 이 페이지는 동적 배열, 고정 크기 배열, 슬라이스, 그리고 그것들을
다루기 좋게 만드는 메서드들을 다룹니다.

## 기초

배열 리터럴은 원소를 대괄호 안에 나열합니다. `<<`는 덧붙이고, `.len`은 세며,
`[i]`는 원소 하나를 읽습니다:

```v
fn main() {
    mut names := []string{}
    names << 'Ada'
    names << 'Grace'
    println(names)
    println(names.len)
    println(names[0])
}
```
```output
['Ada', 'Grace']
2
Ada
```

타입은 항상 직접 쓸 수 있습니다: `[]int`, `[]string`, `[][]f64`(배열의 배열).
원소 타입은 리터럴이나 덧붙이는 값들에서 추론됩니다.

### 크기를 지정해 만들기

`[]T{len: n}`은 영값 `n`개를 만들고, `init:`이 그것을 채우며, `cap:`은
길이를 바꾸지 않고 공간을 예약합니다:

```v
fn main() {
    zeros := []int{len: 3}
    sevens := []int{len: 3, init: 7}
    roomy := []int{cap: 10}
    println(zeros)
    println(sevens)
    println(roomy.len)
    println(roomy.cap)
}
```
```output
[0, 0, 0]
[7, 7, 7]
0
10
```

### 경계 검사

인덱싱은 검사됩니다. 끝을 넘어 읽거나 쓰면 메모리에 우연히 있는 값을 건드리는
대신 패닉합니다:

```v ignore
fn main() {
    a := [1, 2, 3]
    println(a[3]) // V panic: array.get: index out of range (i,a.len):3, 3
}
```

그 패닉이 핵심입니다: 범위를 벗어난 인덱스는 조용한 버그가 아니라 시끄러운
버그입니다.

### 반복

`for v in a`는 값들을, `for i, v in a`는 인덱스도, `for mut v in a`는 각
원소에 대한 가변 참조를 내놓습니다:

```v
fn main() {
    mut nums := [10, 20, 30]
    for n in nums {
        println(n)
    }
    for i, n in nums {
        println('${i}: ${n}')
    }
    for mut n in nums {
        n *= 2
    }
    println(nums)
}
```
```output
10
20
30
0: 10
1: 20
2: 30
[20, 40, 60]
```

## 슬라이스

슬라이스는 배열 원소들에 대한 뷰이며, 범위로 씁니다:

```v
fn main() {
    data := [1, 2, 3, 4, 5]
    println(data[1..4])
    println(data[..2])
    println(data[3..])
    println(data[..])
}
```
```output
[2, 3, 4]
[1, 2]
[4, 5]
[1, 2, 3, 4, 5]
```

시작은 포함이고 끝은 제외이므로, `data[1..4]`는 원소 1, 2, 3을 담습니다.
`a[n]`은 처음 `n`개를 버리고 `..n`은 `n`에서 멈춥니다.

### 음수 인덱스와 `#` 게이트

그냥 인덱싱하면 음수를 거부합니다 (`error: negative index -1`). 배열과
대괄호 사이의 `#`이 끝에서부터 세는 형태를 켭니다:

```v
fn main() {
    a := [0, 1, 2, 3, 4, 5, 6, 7, 8, 9]
    println(a#[-1])
    println(a#[-3..])
    println(a#[..-3])
    println(a#[20..30])
}
```
```output
9
[7, 8, 9]
[0, 1, 2, 3, 4, 5, 6]
[]
```

`a#[-1]`은 마지막 원소, `a#[-3..]`은 마지막 세 개, `a#[..-3]`은 마지막 세
개를 버린 것입니다. 슬라이스에서 `#` 형태는 범위를 잘라 내기도 합니다:
10개짜리 배열에 `a#[20..30]`은 패닉이 아니라 빈 배열입니다.

### 슬라이스는 메모리를 공유한다

슬라이스는 부모의 버퍼를 가리킵니다. 슬라이스를 통해 쓰면 부모에 씁니다:

```v
fn main() {
    mut a := [1, 2, 3, 4, 5]
    mut s := unsafe { a[1..4] }
    s[0] = 99
    println(a)
    s << 6
    println(a)
    println(s)
}
```
```output
[1, 99, 3, 4, 5]
[1, 99, 3, 4, 5]
[99, 3, 4, 6]
```

`s[0] = 99`가 `a[1]`을 바꿨습니다. 덧붙이는 것은 다릅니다: `s << 6`은
슬라이스를 키우는데, 그러면 먼저 기반 저장소를 복제하므로 `a`는 그대로입니다.
`unsafe` 블록은 예제를 조용히 유지하기 위해 있을 뿐입니다 - 가변 배열에서
(또는 가변 변수로) 슬라이스를 만들면 V가 알림을 출력합니다. 나중에 덧붙이면
복제되기 때문입니다. 처음부터 독립적인 복사본을 원하면 `.clone()`을 쓰세요:

```v
fn main() {
    a := [1, 2, 3]
    b := a.clone()
    println(b)
}
```
```output
[1, 2, 3]
```

## 고정 크기 배열

`[N]T`는 길이가 타입의 일부인 배열입니다. 자라지 않고, 값입니다: 대입하면
전체가 복사됩니다.

```v
fn main() {
    mut f := [3]int{init: 1}
    mut g := f
    g[0] = 9
    println(f)
    println(g)
}
```
```output
[1, 1, 1]
[9, 1, 1]
```

`f`는 `[1, 1, 1]`로 남고 `g`는 `[9, 1, 1]`이 되었습니다. 크기가 명세의
일부인 버퍼 - 4바이트 헤더, 색상 3원소 - 에는 고정 배열을, 자라는 모든
것에는 `[]T`를 쓰세요.

쉽게 걸리는 세부 사항 두 가지: 고정 배열은 리스트가 아니라 `{}`나
`{init: value}`로 초기화합니다 (`[3]int{1, 2, 3}`은
`array initializer elements must use square brackets` 에러입니다), 그리고
고정 배열을 슬라이스하면 보통의 동적 배열이 됩니다: `f[1..]`은 `[]int`.

## 외워 둘 만한 메서드

배열 메서드는 프로그램이 목록에 하는 일의 대부분을 덮습니다:

```v
fn main() {
    mut nums := [5, 3, 9, 1]
    nums.sort()
    println(nums)
    nums.sort(a > b)
    println(nums)
    println(nums.index(9))
    println(nums.index(42))
    println(nums.contains(3))
    println(nums.filter(it % 2 == 0))
    println(nums.map(it * 2))
    println(nums.any(it == 3))
    println(nums.all(it > 0))
    println(nums.count(it > 3))
    println(['a', 'b'].join('-'))
}
```
```output
[1, 3, 5, 9]
[9, 5, 3, 1]
0
-1
true
[]
[18, 10, 6, 2]
true
true
2
a-b
```

`it`은 `filter`, `map`, `any`, `all`, `count`에서 현재 원소입니다.
`sort()`는 오름차순, `sort(a > b)`는 내림차순으로 정렬합니다. `index`는 값이
없으면 `-1`을 반환합니다.

삽입과 제거는 원소들을 옮깁니다:

```v
fn main() {
    mut a := [3, 1, 2]
    a.insert(1, 9)
    a.prepend(0)
    println(a)
    println(a.pop())
    a.pop_left()
    a.delete(0)
    println(a)
}
```
```output
[0, 3, 9, 1, 2]
2
[9, 1]
```

`pop`은 마지막 원소를, `pop_left`는 첫 원소를, `delete(i)`는 `i` 위치의
원소를 제거합니다. `reverse()`는 뒤집힌 복사본을 반환하고,
`reverse_in_place()`는 배열 자체를 뒤집습니다.

## arrays 모듈

표준 라이브러리의 `arrays` 모듈은 모든 배열에 어울리지 않는 알고리즘들을
담습니다: 검색, 폴딩, 청킹, 집합 같은 연산.

```v
import arrays

fn main() {
    println(arrays.sum([1, 2, 3])!)
    println(arrays.max([3, 1, 2])!)
    println(arrays.binary_search([1, 3, 5, 7], 5)!)
}
```
```output
6
3
2
```

실패할 수 있는 함수는 결과를 반환하므로 `!`로 풉니다; 전체 목록은
`v doc arrays`에 있습니다.

## 더 깊이 들어가기

- **배열 변수는 데이터가 아니라 헤더입니다.** 포인터, 길이, 용량을
  들고 있습니다. `mut b := a`는 헤더를 복사하므로 `b[0] = 99`는 `a`를
  통해서도 보입니다. `.clone()`은 버퍼를 복사합니다.
- **V의 소유권 검사는 안전하지 않은 별칭을 막습니다.** 불변 변수의 배열을
  `mut` 변수로 복사하는 것은 거부됩니다:
  `` `c` aliases mutable data from an immutable value, clone it first (or use `unsafe`) ``.
- **용량은 기하급수적으로 자랍니다.** 배열이 가득 차면 덧붙이기가 용량을
  두 배로 만듭니다(2, 4, 8, 16...), 그래서 `<<`가 평균적으로 저렴합니다:

  ```v
  fn main() {
      mut a := []int{}
      for i in 0 .. 5 {
          a << i
      }
      println(a.len)
      println(a.cap)
  }
  ```
```output
5
8
```

- **배열을 덧붙이면 그 원소들이 덧붙습니다.** 둘 다 `[]int`일 때 `a << b`는
  `a`를 `b`의 모든 원소로 확장하고, `[0, ...a, 5]`는 리터럴 안에서 배열을
  펼칩니다:

  ```v
  fn main() {
      mut a := [1, 2]
      b := [3, 4]
      a << b
      println(a)
      println([0, ...a, 5])
  }
  ```
```output
[1, 2, 3, 4]
[0, 1, 2, 3, 4, 5]
```

- **`join`은 문자열용입니다.** `['a', 'b'].join('-')`가 동작하는 것은 원소
  타입이 `string`이기 때문입니다; `[1, 2].join('-')`은
  `unknown function: join`입니다. 먼저 `.map(it.str())`로 변환하세요.

## 흔한 실수

| 실수 | 무슨 일이 일어나는가 | 해결 |
|---|---|---|
| `a[a.len]` 읽기 | `V panic: array.get: index out of range` | `0 .. a.len - 1` 범위만 인덱싱 |
| `a[-1]` | `error: negative index -1` | `a#[-1]` 사용 |
| `[1, 2].join('-')` | `unknown function: join` | 먼저 문자열로 매핑 |
| 불변 배열에 덧붙이기 | `a` is immutable, declare it with `mut` | `mut a := ...` |
| `b := a`가 복사한다 기대 | 두 이름이 버퍼를 공유 | `a.clone()` 사용 |
| 슬라이스에 덧붙이고 부모가 자란다 기대 | 슬라이스가 버퍼를 복제 | 부모를 유지하거나 슬라이스의 결과 사용 |
| `[3]int{1, 2, 3}` | `array initializer elements must use square brackets` | `[3]int{}` 후 대입, 또는 `{init: 7}` |

## 레퍼런스

| 형태 | 의미 |
|---|---|
| `[]T{}` / `[]T{len: n}` / `[]T{len: n, init: v}` / `[]T{cap: n}` | 동적 배열 생성 |
| `[N]T{}` / `[N]T{init: v}` | 고정 배열 생성 |
| `a << v` | 원소 하나 (또는 배열의 모든 원소) 덧붙이기 |
| `a[i]`, `a[i] = v` | 검사되는 인덱스 |
| `a#[-1]` | 끝에서부터 인덱싱 |
| `a[1..3]`, `a[..3]`, `a[1..]`, `a[..]` | 슬라이스 |
| `a#[..-3]`, `a#[-3..]` | 끝에서부터 슬라이스 (범위 잘라냄) |
| `a.len`, `a.cap` | 길이와 용량 |
| `a.clone()` | 독립적인 복사본 |
| `for v in a`, `for i, v in a`, `for mut v in a` | 반복 |
| `a.sort()`, `a.sort(a > b)` | 오름차순 / 비교자로 정렬 |
| `a.filter(it > 0)`, `a.map(it * 2)`, `a.any(...)`, `a.all(...)`, `a.count(...)` | 함수형 헬퍼 |
| `a.contains(v)`, `a.index(v)` | 검색 (없으면 `index`는 `-1`) |
| `a.insert(i, v)`, `a.delete(i)`, `a.prepend(v)`, `a.pop()`, `a.pop_left()` | 위치로 수정 |

## 연습 문제

1. `sort`를 쓰지 않고 `[]int`의 가장 큰 원소를 반환하는 함수를 작성해 보세요.
2. `[][]int` 행렬을 만들어 전치하는 함수를 작성해 보세요.
3. `filter`와 `map`만 사용해 `[1, 2, 3, 4, 5]`를 `[4, 8]`로 만들어 보세요.

## 다음

[맵](ch08-02-maps.md)
