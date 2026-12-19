# Writing a Test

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
