# 맵

맵은 키/값 쌍의 컬렉션입니다: 각 키는 한 번만 나타나고, 키를 조회하는 것은 맵에 항목이 몇 개 있든 빠릅니다. 타입은 `map[K]V`이며, `K`가 키 타입이고 `V`가 값 타입입니다.

맵은 무언가를 세거나, 묶거나, 이름 아래에 기억해 둘 때 맞는 도구입니다.
그것의 반복 순서는 기대면 안 되는 세부 사항이고, 그 한 가지 사실이 나머지 모든 것보다 많은 버그를 만듭니다.

## 기초

```v
fn main() {
    mut ages := map[string]int{}
    ages['Ada'] = 36
    ages['Grace'] = 45
    println(ages['Ada'])
    println(ages.len)
    println(ages['Nobody'])
}
```
```output
36
2
0
```

첫 줄은 빈 맵을 만듭니다. 대입은 삽입하거나 교체하고, `.len`은 항목 수를 세며, 한 번도 설정되지 않은 키를 읽으면 `V`의 영값 - 여기서는 `0` - 을 반환합니다. 그 마지막 동작은 의도된 것입니다: 덕분에 카운터를 먼저 검사하지 않고 `m[k]++`로 쓸 수 있습니다.

리터럴은 한 표현식으로 맵을 채웁니다:

```v
fn main() {
    prices := {
        'book':   12
        'pencil': 2
    }
    println(prices['book'])
    println(prices.len)
}
```
```output
12
2
```

### 키가 존재했나?

영값 때문에 없는 키와 저장된 0을 구별할 수 없습니다. 그게 중요할 때는 `in`으로
포함 여부를 검사하거나 `or`로 읽으세요:

```v
fn main() {
    ages := {
        'Ada': 36
    }
    println('Ada' in ages)
    println('Alan' in ages)
    println(ages['Alan'] or { -1 })
    println(ages['Ada']!)
}
```
```output
true
false
-1
36
```

`ages['Alan']!`은 패닉합니다 - `V panic: map key does not exist` - `!`가 키가
존재한다고 단언하기 때문입니다. 없는 것이 정상이면 `or`를, 없는 것이 듣고
싶은 버그일 때만 `!`를 쓰세요.

### 쓰기

쓰려면 `mut`이 필요합니다. 이미 있는 키에 대입하면 값을 교체합니다:

```v
fn main() {
    mut capitals := map[string]string{}
    capitals['france'] = 'paris'
    capitals['france'] = 'PARIS'
    println(capitals['france'])

    mut counts := map[string]int{}
    counts['a']++
    counts['a']++
    println(counts['a'])
}
```
```output
PARIS
2
```

### 반복

맵 반복은 키와 값을 내놓습니다. 둘 다 선언해야 합니다 - 필요 없는 쪽은 `_`를
쓰세요:

```v
fn main() {
    prices := {
        'book':   12
        'pencil': 2
    }
    mut total := 0
    for _, price in prices {
        total += price
    }
    println(total)
}
```
```output
14
```

`for v in m`은 컴파일 에러입니다:
`declare a key and a value variable when ranging a map`.

**반복 순서에 의존하지 마세요.** V 문서는 현재 삽입 순서를 설명하지만, 그
보장은 명시적으로 바뀔 수 있으므로 어떤 키가 먼저 오는지에 로직을 쌓지
마세요. 출력이 안정적이어야 하면 키를 모아 정렬하세요:

```v
fn main() {
    prices := {
        'book':   12
        'pencil': 2
    }
    mut keys := prices.keys()
    keys.sort()
    for key in keys {
        println('${key}: ${prices[key]}')
    }
}
```
```output
book: 12
pencil: 2
```

### 삭제와 비우기

```v
fn main() {
    mut cache := map[string]int{}
    for i in 0 .. 4 {
        cache['k${i}'] = i
    }
    assert cache.len == 4
    cache.delete('k1')
    assert cache.len == 3
    assert 'k1' !in cache
    cache.clear()
    assert cache.len == 0
}
```

## 어떤 타입이든 값으로

맵 값 자체가 컬렉션일 수 있고, 그룹짓기와 세기가 보통 그렇게 쓰입니다:

```v
fn main() {
    mut words := map[string][]int{}
    words['a'] << 1
    words['a'] << 2
    println(words['a'])
    println(words.len)
}
```
```output
[1, 2]
1
```

없는 키에 대한 `words['a']`는 빈 배열로 읽히고, 그다음 `<<`가 그것을
채웁니다 - 쓰기가 항목을 만드는 것입니다. 중첩 맵도 쓰기에 대해서는 같게
동작합니다:

```v
fn main() {
    mut m := map[string]map[string]int{}
    m['a']['b'] = 1
    println(m['a']['b'])
    println(m.len)
}
```
```output
1
1
```

없는 중첩 키를 읽는 것은 여전히 영값을 반환하므로 `m['missing']['x']`는
`0`입니다; 안쪽 맵을 만드는 것은 쓰기뿐입니다.

## 맵은 참조다

맵 변수는 공유 데이터를 가리키고, V 0.5.3은 그 참조를 대입으로 복사하는 것을
허용하지 않습니다:

```v ignore
fn main() {
    m := {
        'a': 1
    }
    n := m // error: cannot copy map: call `move` or `clone` method (or use a reference)
}
```

독립적인 복사본에는 `.clone()`을 쓰거나, 맵을 함수에 넘기세요:

```v
fn add(mut m map[string]int) {
    m['x'] = 1
}

fn main() {
    mut m := map[string]int{}
    add(mut m)
    println(m.len)
    mut c := m.clone()
    c['y'] = 2
    println(m.len)
    println(c.len)
}
```
```output
1
1
2
```

struct에 저장된 맵은 그 필드를 읽는 누구와도 공유됩니다:

```v
struct Registry {
mut:
    counts map[string]int
}

fn (mut r Registry) add(word string) {
    r.counts[word]++
}

fn main() {
    mut r := Registry{}
    r.add('the')
    r.add('the')
    r.add('cat')
    println(r.counts['the'])
    println(r.counts.len)
}
```
```output
2
2
```

## 키

지원되는 키 타입에는 문자열, 정수, 불리언, 룬, enum, 부동소수점이 있습니다:

```v
enum Color {
    red
    green
}

fn main() {
    mut by_color := map[Color]int{}
    by_color[.red] = 1
    println(by_color[.red])

    mut by_rune := map[rune]int{}
    by_rune[`a`] = 2
    println(by_rune[`a`])

    mut by_bool := map[bool]string{}
    by_bool[true] = 'yes'
    println(by_bool[true])

    mut by_float := map[f64]int{}
    by_float[1.5] = 3
    println(by_float[1.5])
}
```
```output
1
2
yes
3
```

struct는 지원되는 키 타입이 아닙니다:
`map key type 'Key' not supported`. 배열은 0.5.3에서 키로 받아들여지지만,
내용이 아니라 정체성으로 해시합니다 - `[1, 2]`에 저장하고 새 `[1, 2]`
리터럴로 조회해도 항목을 찾지 못합니다. 대신 문자열, 정수, enum 키를
쓰세요.

## 더 깊이 들어가기

- **순서는 의존하지 말아야 할 세부 사항입니다.** 오늘은 삽입 순서를 따르지만,
  문서는 그것이 바뀔 수 있다고 허용합니다; 어떤 순서든 우연으로
  취급하세요.
- **`keys()`와 `values()`는 맵의 반복 순서를 따릅니다**, 그것에 의존해서는
  안 되며; 출력에 쓰기 전에 정렬하세요.
- **동등 비교는 내용을 비교합니다.** `m == n`은 두 맵이 중첩 값을 포함해 같은
  키와 값을 가질 때 참입니다:

  ```v
  fn main() {
      a := {
          'x': 1
      }
      b := {
          'x': 1
      }
      c := {
          'x': 2
      }
      println(a == b)
      println(a == c)
  }
  ```
```output
true
false
```

- **반복 중 삭제나 삽입**은 틀리기 쉽습니다. 키를 먼저 모은 뒤 삭제하거나
  갱신하세요.
- **`for k, mut v in m`은 값을 제자리에서 편집합니다**, 맵을 정규화할 때
  편리합니다:

  ```v
  fn main() {
      mut m := {
          'a': 1
      }
      for _, mut v in m {
          v += 10
      }
      println(m['a'])
  }
  ```
```output
11
```

- **맵 조회는 해시 조회입니다.** 평균 비용이 항목 수에 따라 자라지 않으므로,
  포함 여부 확인에서 맵이 배열 스캔을 이깁니다.

## 흔한 실수

| 실수 | 무슨 일이 일어나는가 | 해결 |
|---|---|---|
| `for v in m` | `declare a key and a value variable when ranging a map` | `for k, v in m` 또는 `for _, v in m` |
| `n := m` | `cannot copy map: call move or clone method` | `m.clone()`, 또는 함수에 넘기기 |
| 맵 반복 순서에 의존 | 문서가 순서 변경을 허용 | 먼저 키를 정렬 |
| 없는 키를 에러로 취급 | 영값을 받거나, `!`면 패닉 | `in` 또는 `or` 사용 |
| `m['missing']!` | `V panic: map key does not exist` | `or { ... }` 사용 |
| struct를 키로 | `map key type 'Key' not supported` | 문자열이나 enum 사용 |
| 배열을 키로 쓰고 내용 동등을 기대 | 조회는 정체성 기준; 새 리터럴은 놓침 | 문자열 키 사용 |
| `mut` 없이 맵에 쓰기 | `` `m` is immutable, declare it with `mut` to make it mutable `` | `mut m := ...` |

## 레퍼런스

| 형태 | 의미 |
|---|---|
| `map[K]V{}` | 빈 맵 |
| `{'a': 1, 'b': 2}` | 리터럴 (타입 추론) |
| `m[k]` | 읽기, 없으면 영값 |
| `m[k] = v` | 삽입 또는 교체 (`mut` 필요) |
| `m[k]++` | 0에서 시작해 증가 |
| `k in m`, `k !in m` | 포함 여부 |
| `m[k] or { default }` | 폴백과 함께 읽기 |
| `m[k]!` | 읽기, 없으면 패닉 |
| `m.len` | 항목 수 |
| `m.delete(k)`, `m.clear()` | 하나 / 전부 제거 |
| `m.keys()`, `m.values()` | 키 / 값 (순서에 의존하지 말 것) |
| `m.clone()` | 독립적인 복사본 |
| `m == n` | 내용 동등 |
| `for k, v in m`, `for k, mut v in m` | 반복 (순서에 의존하지 말 것) |

## 연습 문제

1. `fn invert(m map[string]int) map[int]string`을 작성해 보세요.
2. 문자열 슬라이스에서 가장 흔한 단어를 알려 주는 함수를 작성해 보세요.
3. `map[[]int]bool`에 한 배열로 저장하고 동등한 리터럴로 조회하면 어떻게 되는지 예측한 뒤, 확인하고 결과를 설명해 보세요.

## 다음

[문자열](ch08-03-strings.md)
