# Chapter 4: 소유권과 메모리

모든 프로그램은 메모리를 관리합니다: 값을 만들고, 쓰고, 결국에는 놓아주어야
합니다. 그 마지막 단계를 누가 책임지는지는 언어마다 다릅니다. V의 답은
기본적으로 안전하게 - 가비지 컬렉터 - 그리고 필요할 때 직접 제어할 수 있는
명시적인 방법들을 제공하는 것입니다.

이 장은 그 정신 모델을 세웁니다. 다섯 절이 더 깊이 들어갑니다:

- [스택과 힙](ch04-01-stack-and-heap.md) - 값이 사는 곳.
- [가비지 컬렉션](ch04-02-garbage-collection.md) - 메모리 해제의 기본 정책.
- [Autofree](ch04-03-autofree.md) - 컬렉터 없이 해제하기.
- [참조](ch04-04-references.md) - 값이 어떻게 공유되고 바뀌는가.
- [Memory Internals](ch04-05-memory-internals.md) - layout, attributes and the collector reference.

## 한 그림으로 보는 모델

세 가지 질문이 이 장 전체를 덮습니다:

1. **값은 어디에 사는가?** 스택(빠름, 작음, 반환 시 해제) 또는 힙(동적, 공유됨, 정책에 의해 해제).
2. **힙 메모리는 누가 해제하는가?** 기본은 Boehm 가비지 컬렉터입니다. 대신 `-gc none`, `-prealloc`, `-autofree`를 선택할 수 있습니다.
3. **값을 누가 바꿀 수 있는가?** `mut` 변수나 `mut` 인자만 - struct 필드라면 `mut`으로 선언된 필드만.

## 복사 대 공유

값 타입은 대입 시 복사됩니다:

```v
struct Point {
mut:
    x int
    y int
}

fn main() {
    a := Point{x: 1, y: 2}
    mut b := a
    b.x = 99
    println(a)
    println(b)
}
```
```output
Point{
    x: 1
    y: 2
}
Point{
    x: 99
    y: 2
}
```

`a`는 그대로입니다: `b`는 독립적인 복사본입니다.

배열은 다르게 동작합니다 - 변수는 공유 버퍼를 가리키는 헤더입니다:

```v
fn main() {
    mut a := [1, 2, 3]
    mut b := a
    b[0] = 99
    println(a)
}
```
```output
[99, 2, 3]
```

둘 다 `[99, 2, 3]`을 출력합니다. 독립적인 배열이 필요하면 `.clone()`을
쓰세요. 자세한 내용은 [참조](ch04-04-references.md)에서 설명합니다.

## 메모리 정책 고르기

| 상황 | 사용 |
|---|---|
| 일반 프로그램, 서버 | 기본 GC - 아무것도 하지 않음 |
| 짧게 사는 도구나 배치 작업 | `-gc none` |
| 일회성, 단일 스레드 배치 작업 | `-prealloc` |
| 컬렉터를 배포할 수 없음 | `-autofree` |
| 이동 후 사용을 컴파일 시점에 잡기 | `-ownership` |
| 경쟁 상태를 테스트하고 싶음 | 기본 GC + `-race` |

모드들은 [가비지 컬렉션](ch04-02-garbage-collection.md)에서 비교합니다.

## 0.5.x의 새로운 것

V 0.5.2는 VGC(동시 마크 앤 스윕 컬렉터)와, 이동된 값을 다시 쓰는 것을
거부하는 선택적 `-ownership` 검사기를 추가했습니다. 둘 다
[가비지 컬렉션](ch04-02-garbage-collection.md)에서 다룹니다.

## 요약

이제 V의 메모리 이야기의 윤곽을 알게 되었습니다: 스택과 힙 배치, 기본 GC,
선택적 수동 모드, 그리고 무엇이 바뀔 수 있는지 제어하는 `mut`. 다음 장에서는
V에서 데이터를 묶는 주된 방법인 struct를 살펴봅니다.

## 다음

[Chapter 5: Struct](ch05-structs.md)
