# Chapter 3: 공통 개념

언어의 핵심입니다: 모든 V 프로그램이 사용하는 개념들. 각 절이 완전한 페이지이므로, 장을 순서대로 읽어도 되고 한 주제로 건너뛰어도 됩니다.

## 배우게 될 것

- [변수와 가변성](ch03-01-variables.md) - `:=`, `mut`, 가려짐(shadowing) 규칙, 상수.
- [데이터 타입](ch03-02-data-types.md) - 정수, 부동소수점, 불리언, 문자열, 룬(rune), 변환.
- [함수](ch03-03-functions.md) - 매개변수, 반환 값, 가변 인자, 값으로서의 함수.
- [주석](ch03-04-comments.md) - 줄 주석과 블록 주석.
- [제어 흐름](ch03-05-control-flow.md) - `if`, `for`, `match`.
- [변수와 타입](ch03-06-by-example-variables-and-types.md)
- [제어 흐름](ch03-07-by-example-flow-of-control.md)

## 맛보기

이 장의 모든 것이 짧은 프로그램 하나에 등장합니다: 함수, 루프, 조건문,
문자열 보간.

```v
fn classify(n int) string {
    if n < 0 {
        return 'negative'
    }
    if n == 0 {
        return 'zero'
    }
    return 'positive'
}

fn main() {
    for n in [-1, 0, 1] {
        println('${n}: ${classify(n)}')
    }
}
```
```output
-1: negative
0: zero
1: positive
```

## 이 장을 읽는 방법

- **V가 처음이라면:** 페이지를 순서대로 읽으세요. *더 깊이 들어가기* 섹션이 무겁게 느껴지면 거기서 멈추고 나중에 돌아오세요.
- **무언가를 찾아보는 중이라면:** 각 페이지는 참조 표와 실수 표로 끝납니다 - 바로 그리로 건너뛰세요.
- **고급 독자라면:** *더 깊이 들어가기* 섹션이 컴파일러 동작, 경계 사례, 성능을 다룹니다.

## 요약

이 장을 마치면 작은 V 프로그램을 읽고 쓸 수 있습니다. 다음 장은 그 프로그램들의 메모리에 무슨 일이 일어나는지 설명합니다.

## 다음

[Chapter 4: 소유권과 메모리](ch04-ownership-and-memory.md)
