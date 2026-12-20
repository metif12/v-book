# 테스트 작성하기

테스트는 이름이 `_test.v`로 끝나는 파일에, 이름이 `test_`로 시작하는 함수로
삽니다:

```v ignore
// math_test.v
module main

fn add(a int, b int) int {
    return a + b
}

fn test_add() {
    assert add(2, 3) == 5
    assert add(-1, 1) == 0
}
```

파일을 실행하거나, 디렉터리를 실행하세요:

```bash
v math_test.v
v test .
```

`_test.v` 파일은 자체 프로그램으로 컴파일되므로 일반 빌드에 전혀 영향을 주지
않습니다. `v test .`는 디렉터리 트리를 돌며 그 아래의 모든 `_test.v` 파일을
실행합니다.

## assert가 출력하는 것

`assert`는 표현식이 참인지 검사하고, 실패하면 프로그램을 중단합니다. 비교의
양쪽 값이 출력되므로, 예상 밖의 값이 스스로를 드러냅니다:

```v
fn parse_size(text string) int {
    assert text.len > 0, 'the size must not be empty'
    return text.int()
}

fn main() {
    println(parse_size('42'))
    println(parse_size('7'))
}
```
```output
42
7
```

통과합니다. 실패하는 assert는 표현식, 양쪽 값, 그리고 메시지를 보고합니다.
`i = 1`일 때 `assert i < 1, 'assertion failed for i: ${i}'`라면:

```console
FAIL: fn main.main: assert i < 1, 'assertion failed for i: ${i}'
   left value: i = 1
  right value: 1
      message: assertion failed for i: 1
V panic: Assertion failed...
```

메시지는 문자열 표현식이면 무엇이든 되므로, 루프 변수를 보간할 수 있습니다.

## 첫 번째 테스트

테스트는 이름이 `_test.v`로 끝나는 파일에, 테스트하는 코드 옆에 삽니다. 그리고 각 테스트는 이름이 `test_`로 시작하는 함수입니다:

```v
fn add(a int, b int) int {
    return a + b
}

fn test_add() {
    assert add(2, 3) == 5
    assert add(-1, 1) == 0
}
```

프로젝트 루트에서 실행하세요:

```bash
v test .
```


## 테스트 실행하기

| 명령 | 실행 대상 |
|---|---|
| `v test .` | 현재 디렉터리 아래의 모든 `_test.v` 파일 |
| `v test path/` | 해당 디렉터리 트리의 모든 테스트 |
| `v path/add_test.v` | 테스트 파일 하나를 직접 (실패 하나를 재현할 때) |


## 실패 읽기

어서션이 실패하면 V는 파일, 줄, 함수, 표현식과 양쪽 값을 보여 줍니다:

```text
FAIL  [2/2] ... add_test.v
add_test.v:7: fn test_add
   > assert add(-1, 1) == 1
     Left value (len: 1): `0`
    Right value (len: 1): `1`
```

왼쪽 값은 표현식이 만들어 낸 것(`0`), 오른쪽은 테스트가 기대한 것(`1`)입니다. 고치는 대상은 코드이거나 기대값입니다 - 여기서는 테스트가 틀렸습니다: `-1 + 1`은 `0`입니다.


## 통과하는 실행

```text
---- Testing... ----------------------------------------------------------------
OK      76.210 ms .../add_test.v
--------------------------------------------------------------------------------
Summary for all V _test.v files: 1 passed, 1 total. Elapsed time: 794 ms, on 1 job.
```

시간은 실행마다 바뀝니다; 중요한 것은 요약 줄 - `1 passed, 1 total` - 입니다.


## 테스트는 어떻게 찾아지나

- 파일 이름이 `_test.v`로 끝나야 합니다.
- 함수 이름이 `test_`로 시작하고 인자를 받지 않아야 합니다.
- 테스트 파일은 옆의 코드와 같은 모듈에 속하므로, 헬퍼를 임포트 없이 직접 호출할 수 있습니다.


## 어서션

`assert`는 테스트의 심장입니다: 표현식을 검사하고, 거짓이면 보고서와 함께
테스트를 중단합니다.

```v
fn test_strings() {
    s := 'V book'
    assert s.contains('book')
    assert s.len == 6
}
```

`bool`이 되는 것은 무엇이든 어서션할 수 있습니다: 비교, 포함 여부(`x in arr`),
`is` 타입 검사, `bool`을 반환하는 함수 호출.

