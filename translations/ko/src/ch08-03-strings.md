# 문자열

V 문자열은 UTF-8 텍스트를 담도록 기대되는 불변 바이트 시퀀스입니다. 불변이라는 것은 문자열을 제자리에서 편집하지 않는다는 뜻입니다: 슬라이스하거나, 새로 만들거나, 빌더를 씁니다. UTF-8이라는 것은 바이트 수와 문자 수가 같지 않다는 뜻입니다 - 이 페이지가 계속 돌아오는 구분입니다.

## 기초

```v
fn main() {
    s := 'Hello'
    println(s.len)
    b := s[0]
    println(b)
    println(typeof(b).name)
    println(s[1..4])
    println(s#[-3..])
    println(s#[..-3])
}
```
```output
5
72
u8
ell
llo
He
```

주목할 세 가지:

- `.len`은 문자 수가 아니라 **바이트** 수입니다.
- `s[0]`은 한 글자 문자열이 아니라 `u8` 바이트입니다.
- 슬라이싱은 배열과 같은 범위 문법을 쓰고, `#`은 끝에서부터의 인덱스를
  가능하게 합니다: `s#[-3..]`은 마지막 세 바이트, `s#[..-3]`은 마지막 세
  개를 버린 것입니다.

문자열은 `+`로 이어지고, 보통의 연산자로 비교되며, `${}`로 보간됩니다:

```v
fn main() {
    mut s := 'abc'
    s += 'def'
    println('joined: ${s}')
    println('abc' < 'abd')
    name := 'V'
    n := 3
    println('hello ${name} ${n + 1}')
}
```
```output
joined: abcdef
true
hello V 4
```

`${...}`는 다른 문자열 리터럴을 포함해 어떤 표현식이든 받으며, 조각들을 `+`로
붙이는 것보다 읽기 좋은 대안입니다.

### 바이트 대 룬

`'héllo'`는 다섯 글자처럼 보이지만, UTF-8에서 `é`는 두 바이트입니다:

```v
fn main() {
    s := 'héllo'
    println(s.len)
    println(s.runes().len)
    println(s.runes())
    println(s.to_upper())
}
```
```output
6
5
[`h`, `é`, `l`, `l`, `o`]
HÉLLO
```

`runes()`는 텍스트를 `[]rune`으로 디코딩하므로 그 길이가 문자 수입니다.
`to_upper()`도 룬을 인식합니다. 인덱싱과 슬라이싱은 그렇지 않습니다: 원시
바이트 위에서 동작하며, 경계를 잘못 주면 다중 바이트 문자를 기꺼이
쪼갭니다.

### 흔한 메서드

```v
fn main() {
    s := 'a,b,c'
    println(s.split(','))
    println(s.split_nth(',', 2))
    println(s.index('b') or { -1 })
    println(s.index('z') or { -1 })
    println(s.contains('b'))
    println(s.count(','))
    println(s.replace(',', '-'))
    println(s.repeat(2))
    println('  hi  '.trim_space())
    println('abc'.reverse())
    println(['a', 'b'].join('-'))
}
```
```output
['a', 'b', 'c']
['a', 'b,c']
2
-1
true
2
a-b-c
a,b,ca,b,c
hi
cba
a-b
```

`index`는 옵션을 반환하므로 `or`와 함께(또는 `if`로 검사해) 씁니다. `join`은
문자열이 아니라 `[]string`의 메서드입니다. `reverse()`는 바이트를
뒤집습니다 - ASCII에는 괜찮지만 다중 바이트 문자가 있는 텍스트에는
틀립니다.

### 이스케이프, 원시 문자열, 여러 줄

```v
fn main() {
    println('a\tb')
    println('line1\nline2')
    println(r'raw\n stays')
    println('\x41')
    s := 'multi
line'
    println(s.len)
}
```
```output
a	b
line1
line2
raw\n stays
A
10
```

작은따옴표 문자열은 이스케이프를 처리합니다 (`\n`, `\t`, `\\`, `\'`, `\xNN`,
`\uNNNN`). 앞에 `r`을 붙이면 백슬래시가 그대로인 원시 문자열이 됩니다.
문자열 리터럴은 여러 줄에 걸칠 수 있고, 개행도 문자열의 일부입니다.

### 변환

```v
fn main() {
    println('42'.int())
    println('3.5'.f64())
    println('true'.bool())
    println('nope'.int())
}
```
```output
42
3.5
true
0
```

변환은 문자열의 메서드이고, 파싱되지 않는 문자열은 에러 대신 영값(`0`,
`false`, `0.0`)을 냅니다. 나쁜 값이 반드시 거부되어야 한다면 먼저 입력을
검사하세요.

## 문자열 만들기

반복적인 `s += piece`도 동작하지만, 루프에서 문자열을 조립할 때 의도된 도구는 빌더입니다:

```v
import strings

fn main() {
    mut b := strings.new_builder(10)
    b.write_string('Hello')
    b.write_u8(` `)
    b.write_string('builder')
    println(b.str())
}
```
```output
Hello builder
```

`strings.Builder`는 `write_string`, `write_u8`, `write_rune` 등을 가진
자랄 수 있는 바이트 버퍼입니다; `str()`이 최종 문자열을 만듭니다. 초기
크기는 힌트일 뿐입니다.

## 더 깊이 들어가기

- **문자열은 불변입니다.** `s[0] = \`x\``는 두 번 거부됩니다: `s`가
  불변이고, `cannot assign to s[i] since V strings are immutable`이기
  때문입니다. 텍스트를 바꾸려면 새 문자열을 만드세요 - 슬라이스, `replace`,
  또는 빌더.
- **슬라이스는 같은 텍스트의 뷰입니다.** `s[1..3]`은 `s`를 바꾸지 않고, 두
  값 모두 유효하게 남습니다: 문자열을 제자리에서 수정할 수 없으므로,
  변수 사이에 공유하는 것은 항상 안전합니다.
- **슬라이싱은 UTF-8을 검증하지 않습니다.** `'é'[0..1]`은 두 바이트 문자의
  한 바이트입니다: 컴파일되고, 깨진 글자를 출력하고, 유효하지 않은 문자열을
  남깁니다. 텍스트가 중요하면 룬 경계에서 슬라이스하세요.
- **`#`은 문자열 슬라이스에도 범위를 잘라 냅니다.** 짧은 문자열에
  `s#[..-3]`은 배열과 마찬가지로 패닉 대신 빈 문자열을 반환합니다.
- **룬 리터럴은 백틱을 씁니다.** `` `a` ``는 `rune`이고 `'a'`는
  문자열입니다. `for c in s.runes() { if c == `x` { ... } }` 같은 비교는 둘을
  섞습니다.
- **`byte`는 사라졌습니다.** 오래된 V 코드는 `byte`라고 하지만, 현재 V는
  `u8`을 쓰며, `s[i]`가 반환하는 것이 그것입니다.
- **`split`은 빈 필드를 유지합니다.** `'a,,b'.split(',')`은 빈 것까지 세
  원소입니다. "빈 것 건너뛰기"를 원하면 `split_any`나 필터를
  쓰세요.

## 흔한 실수

| 실수 | 무슨 일이 일어나는가 | 해결 |
|---|---|---|
| `s.len`을 문자 수로 취급 | 비 ASCII 텍스트에서 틀린 수 | `s.runes().len` |
| `s[i]`를 문자로 취급 | `u8`을 받음 | `s.runes()` 또는 룬의 바이트 슬라이스 |
| `s[0] = \`x\`` | `V strings are immutable` | 새 문자열 만들기 |
| 유니코드 텍스트에 `.reverse()` | 깨진 UTF-8 출력 | `s.runes()`를 뒤집고 join |
| 룬 중간에서 슬라이스 | 유효하지 않은 UTF-8, 깨진 출력 | 룬 경계에서 슬라이스 |
| `index()`를 int로 사용 | 옵션임 | `s.index(x) or { -1 }` |
| 문자열에 숫자 더하기 | `cannot use int literal as string` | 보간: `'${n}'` |
| 검사 없이 파싱 | 잘못된 입력이 `0` / `false`가 됨 | 검증하거나 `strconv` 사용 |

## 레퍼런스

| 형태 | 의미 |
|---|---|
| `'text'`, `r'raw'` | 해석되는 / 원시 리터럴 |
| `\n`, `\t`, `\\`, `\'`, `\xNN`, `\uNNNN` | 이스케이프 |
| `` `a` `` | 룬 리터럴 |
| `s.len` | 바이트 길이 |
| `s[i]` | `i`의 바이트 (`u8`) |
| `s[a..b]`, `s#[-3..]` | 바이트 슬라이스, 끝에서부터 형태 포함 |
| `s + t`, `s += t` | 연결 |
| `'${expr}'` | 보간 |
| `s.runes()`, `s.bytes()` | `[]rune` / `[]u8` 뷰 |
| `s.contains(t)`, `s.starts_with(t)`, `s.ends_with(t)` | 검사 |
| `s.index(t)`, `s.last_index(t)` | 옵셔널 위치 |
| `s.split(d)`, `s.split_nth(d, n)`, `s.rsplit(d)` | 분할 |
| `s.trim_space()`, `s.trim(cutset)` | 다듬기 |
| `s.to_upper()`, `s.to_lower()`, `s.capitalize()` | 대소문자 |
| `s.replace(a, b)`, `s.replace_once(a, b)` | 교체 |
| `s.repeat(n)`, `s.reverse()` | 반복 / 바이트 뒤집기 |
| `s.int()`, `s.f64()`, `s.bool()` | 실패 시 영값으로 변환 |
| `[]string.join(sep)` | 문자열 배열 이어 붙이기 |

## 연습 문제

1. 이름의 문자 수와 바이트 수를 출력하고 차이를 설명해 보세요.
2. 유니코드 텍스트에서 문자열을 올바르게 뒤집는 함수를 작성해 보세요.
3. `strings.Builder`로 루프에서 쉼표로 구분된 문자열 `1,2,3,4,5`를 만들어 보세요.

## 다음

[Chapter 9: 에러 처리](ch09-error-handling.md)
