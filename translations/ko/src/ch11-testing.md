# Chapter 11: 테스팅

V의 테스트 프레임워크는 기본 내장입니다: `_test.v` 파일, `test_`로 시작하는
함수, 그리고 명령 하나. 설치할 테스트 러너도, 고를 어서션 라이브러리도,
연결할 테스트 더블도 없습니다.

## 테스트의 모양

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

## 테스트 파일 자세히

테스트 파일은 보통 테스트하는 코드와 같은 모듈을 선언하므로, 비공개 함수를
호출할 수 있습니다:

```v ignore
// math_test.v
module main

fn test_add() {
    assert add(2, 3) == 5
}
```

전체 스위트를 감싸 실행되는 함수가 둘 있습니다: 첫 테스트 전의
`testsuite_begin`과 마지막 테스트 후의 `testsuite_end` - 공유 픽스처를 열고
다시 닫는 자리입니다.

테스트 함수는 에러를 반환할 수 있습니다. 에러가 함수 밖으로 전파되면 테스트가
실패하는데, 덕분에 에러 타입을 어서션하지 않고도 실패 경로를 테스트할 수
있습니다:

```v ignore
// suite_test.v
module main

import os

fn test_reads_fixture() ! {
    content := os.read_file('testdata/input.txt')!
    assert content.len > 0
}
```

`_test.v` 파일 옆의 `testdata` 폴더는 테스트 러너가 무시하므로, 픽스처를 담을
수 있습니다: 파싱할 텍스트 파일, 일부러 깨뜨린 V 소스, 테스트가 읽어야 하는
그 밖의 무엇이든. `@VEXE`는 컴파일러의 경로를 담고 있어, 테스트가 자신이
실행되는 툴체인을 찾을 수 있습니다:

```v ignore
import os

fn test_compiler_exists() {
    assert os.exists(@VEXE)
}
```

## 일부만 실행하기

```bash
v test .                          # everything below this folder
v test math_test.v                # one file
v -stats test .                   # per-test timing and assertion counts
v test . -run-only test_add       # only the matching glob pattern
```

`-run-only`는 쉼표로 구분된 글롭 패턴 목록을 받습니다. 와일드카드가 없으면
패턴은 테스트 이름과 정확히 일치해야 하고, `test_add*`는 `test_add`와
`test_add_negative`에 맞습니다. 맞는 함수가 없는 `_test.v` 파일은 통째로
건너뜁니다.

`-stats`는 각 테스트를 이름, 시간, 수행한 어서션 수와 함께 보고합니다:

```console
OK    [1/3]     0.000 ms     1 assert | main.test_add()
OK    [2/3]     0.000 ms     1 assert | main.test_add_negative()
FAIL  [3/3]     0.000 ms     1 assert | main.test_fails_on_purpose()
```

## 더 깊이 들어가기

**어서션은 계속 갈 수 있습니다.** 프로토타이핑 중에는 중단하는 어서션이 첫
실패 이후의 모든 것을 가립니다. 함수에 `@[assert_continues]`를 달면 실패하는
모든 어서션이 출력되고 함수는 계속 진행합니다:

```v
@[assert_continues]
fn check(values []int) {
    assert values.len > 2
    assert values[0] == 1
}

fn main() {
    check([1, 2, 3])
    println('all checks done')
}
```
```output
all checks done
```

실패하는 실행은 첫 번째에서 멈추는 대신 각 어서션을 보고합니다:

```console
FAIL: fn main.check: assert values.len > 2
   left value: values.len = 2
  right value: 2
FAIL: fn main.check: assert values[0] == 0
   left value: values[0] = 1
  right value: 0
```

이 속성은 테스트 함수에서도 동작합니다: 그것을 단 실패하는 테스트는 첫
번째만이 아니라 실패한 모든 어서션을 보고합니다.

**어서션은 프로덕션 빌드에서 사라집니다.** `-prod`로 컴파일하면 모든
`assert`가 제거됩니다. 어서션은 개발 중 불변식을 문서화하는 것이지, 검증
계층이 아닙니다. 잘못된 입력을 거부하는 것을 assert에 의존하는 프로그램은
프로덕션에서 그런 검사가 없습니다.

**`-stats`는 테스트마다 어서션을 셉니다.** 보고서의 수는 그 함수에서 실행된
assert 수이며, 일찍 반환하는 테스트를 발견하는 빠른 방법입니다.

## 흔한 실수

| 실수 | 무슨 일이 일어나는가 | 해결 |
|---|---|---|
| 파일 이름이 `_test.v`가 아님 | `v test`가 무시 | `name_test.v`로 이름 바꾸기 |
| 함수 이름이 `test_`로 시작하지 않음 | 실행되지 않음 | `test_` 접두사 붙이기 |
| `v -assert continues` | 알 수 없는 옵션 | `@[assert_continues]` 사용 |
| 프로덕션에서 assert에 의존 | `-prod`가 제거 | 명시적으로 검증 |
| 테스트가 실수로 에러를 반환 | "failed propagation"과 함께 테스트 실패 | 처리하거나 어서션하기 |
| 메시지 없는 assert | 보고서에 표현식만 표시 | `, 'context ${x}'` 추가 |

## 레퍼런스

| 형태 | 의미 |
|---|---|
| `_test.v` | 테스트 파일을 표시하는 접미사 |
| `fn test_name()` | 테스트 함수 |
| `assert cond, 'message'` | 검사, 실패 시 중단 |
| `@[assert_continues]` | 모든 실패를 보고하고 계속 |
| `testsuite_begin` / `testsuite_end` | 스위트 전/후 실행 |
| `testdata/` | 러너가 무시하는 픽스처 폴더 |
| `@VEXE` | V 컴파일러의 경로 |
| `v test .` | 디렉터리 아래 모든 테스트 실행 |
| `v test file_test.v` | 테스트 파일 하나 실행 |
| `v -stats test .` | 테스트별 시간과 어서션 수 |
| `v test . -run-only PAT` | 일치하는 테스트만 실행 |
| `-prod` | 모든 assert 제거 |

## 연습 문제

1. 앞에서 작성한 함수에 대한 `_test.v` 파일을 작성해 보세요. 성공 경로와 실패 경로에 각각 테스트 하나씩 넣으세요.
2. 테스트 함수에 `@[assert_continues]`를 달고, 모두 실패하는 어서션 세 개를 넣은 뒤 보고서 전체를 읽어 보세요.
3. `testdata/` 폴더에 픽스처 파일을 넣고 테스트에서 읽어 보세요.
