# Hello World

모든 V 프로그램은 어디선가 시작합니다. 이 페이지는 그 의식 전체를 예제로 보여 줍니다 - 설명은 [Hello, World!](ch01-02-hello-world.md)를 참고하세요.

## 가장 작은 프로그램

```v
fn main() {
	println('Hello, World!')
}
```
```output
Hello, World!
```

`main`은 진입점이고, `println`은 표준 출력에 한 줄을 씁니다.

## 한 줄 안의 값들

문자열 보간은 작은따옴표 안에서 `${...}`를 사용합니다:

```v
fn main() {
	name := 'V'
	println('Hello, ${name}!')
	println('2 + 3 = ${2 + 3}')
}
```
```output
Hello, V!
2 + 3 = 5
```

## 주석

```v
// A comment on its own line.
fn main() {
	/* A block comment
	   can span lines. */
	println('still runs') // and one at the end of a line
}
```
```output
still runs
```

## 문장은 순서대로 실행됩니다

중괄호가 문장을 묶고, 세미콜론은 없으며, `main`은 그것들을 위에서 아래로 실행합니다:

```v
fn main() {
	println('first')
	println('second')
}
```
```output
first
second
```

## 다음

이어서 [Chapter 2: 프로젝트 구성하기](ch02-building-a-project.md)을 읽거나, 전체 이야기는 [Chapter 1: 시작하기](ch01-getting-started.md)를 읽으세요.
