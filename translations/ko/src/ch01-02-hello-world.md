# Hello, World!

모든 책이 시작하는 첫 프로그램:

```v
fn main() {
    println('Hello, World!')
}
```
```output
Hello, World!
```

`hello.v`로 저장한 뒤 실행하세요:

```bash
v run hello.v
```

## 프로그램은 무엇으로 이루어져 있나

- `fn main()` - 진입점입니다. 모든 실행 파일에는 정확히 하나의 `main`
  함수가 있고, V는 여기서 시작해 함수가 반환되면 멈춥니다.
- `println(...)` - 인자와 개행을 출력하는 내장 함수입니다.
- `'Hello, World!'` - 문자열 리터럴입니다. V 문자열은 작은따옴표로 씁니다.

## 여러 가지 방법으로 실행하기

| 명령 | 하는 일 |
|---|---|
| `v run hello.v` | 메모리에서 컴파일하고 즉시 실행 |
| `v hello.v` | `hello.exe`(Windows) 또는 `hello` 빌드 |
| `v -o hello.exe hello.v` | 원하는 이름으로 빌드 |
| `v -o hello.c hello.v` | C 단계에서 멈추고 생성된 소스 저장 |

마지막 것은 한 번쯤 볼 가치가 있습니다: V는 C를 거쳐 컴파일합니다. `hello.v`는 C가 되고, C 컴파일러가 실행 파일을 빌드합니다. 그래서 V는 컴파일이 빠르면서도 작은 네이티브 바이너리를 만들어 냅니다.

## stderr로 출력하기

`println`은 표준 출력에 쓰고, `eprintln`은 표준 에러에 씁니다. 진단 메시지는 바로 이곳에 속합니다:

```v
fn main() {
    println('Hello, World!')
    eprintln('and this goes to stderr')
}
```
```output
Hello, World!
and this goes to stderr
```

터미널에서는 두 줄 모두 보이지만, 셸은 둘을 따로 리다이렉트할 수 있습니다
(`program > out.txt 2> err.txt`).

## 주석

```v
fn main() {
    // a single-line comment
    /*
    a block comment
       /* it can nest */
    */
    println('Hello, World!') // at the end of a line
}
```
```output
Hello, World!
```

## 아주 작은 변형

```v
fn main() {
    name := 'V'
    println('Hello, ${name}!')
}
```
```output
Hello, V!
```

`${...}`는 어떤 표현식이든 문자열에 보간합니다.

## 흔한 실수

| 실수 | 무슨 일이 일어나는가 | 해결 |
|---|---|---|
| `fn main()` 누락 | 링커에 진입점이 없음 | 추가하기 |
| `fn` 없이 `main()` 작성 | 파싱 에러 | `fn main() { ... }` |
| 괄호 불균형 | 해당 줄을 가리키는 파싱 에러 | `(`와 `)` 세어 보기 |
| 다른 폴더에서 `v run` 실행 | 파일을 찾지 못함 | 경로를 넘기거나 먼저 `cd` |

## 연습 문제

1. 인사말을 바꾸고 `v run`으로 실행해 보세요.
2. `v`로 빌드하고 만들어진 실행 파일을 실행해 보세요.
3. 이름을 stdout에, 경고를 stderr에 출력하는 프로그램을 작성해 보세요.

## 다음

[Hello, V!](ch01-03-hello-v.md)
