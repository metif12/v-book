# Chapter 11: 테스팅

V의 테스트 프레임워크는 기본 내장입니다: `_test.v` 파일, `test_`로 시작하는
함수, 그리고 명령 하나. 설치할 테스트 러너도, 고를 어서션 라이브러리도,
연결할 테스트 더블도 없습니다.

## In this chapter

- [Writing a Test](ch11-01-writing-a-test.md)
- [Test Files and Running Tests](ch11-02-test-files-and-running-tests.md)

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
