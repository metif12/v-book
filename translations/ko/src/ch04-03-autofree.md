# Autofree

Autofree는 가비지 컬렉터를 실행하는 대신 컴파일 시점에 각 값의 수명을 추적하며
컴파일러가 `free` 호출을 대신 삽입하는 모드입니다.

```bash
v -autofree main.v
```

## 사고 방식

모든 힙 값에는 소유자가 있습니다. 소유자가 스코프를 벗어나면 컴파일러가 그
스코프 끝에 해제를 배치합니다. 값을 반환하면 소유권이 호출자에게 이동하고,
struct에 저장하면 그리로 이동합니다.

```v
fn build(n int) []int {
    mut data := []int{}
    for i in 0 .. n {
        data << i
    }
    return data // ownership moves to the caller
}

fn main() {
    result := build(4)
    println(result)
}
```
```output
[0, 1, 2, 3]
```

## 대가

컴파일러는 따라갈 수 있는 것만 해제할 수 있습니다. 분석이 안전하다고 증명할 수
없는 방식으로 값을 공유하는 코드는 새게 두지 않고 거부되며, 규칙은 추적
컬렉터의 것보다 엄격합니다. 그래서 autofree는 기본값이 아니라 제약이 있는
환경을 위한 선택입니다.

## 언제 쓰나

- 컬렉터를 배포할 수 없을 때 (임베디드 타깃, WASM, 실시간에 가까운 코드).
- 스코프 끝에서 결정적으로 메모리를 해제하고 싶을 때.
- 일반 프로그램에는 아닙니다 - 컬렉터가 더 너그럽습니다
  ([가비지 컬렉션](ch04-02-garbage-collection.md)).

## 컬렉터와 비교

| | GC (기본) | Autofree |
|---|---|---|
| 누가 해제 | 런타임의 컬렉터 | 컴파일러, 정적으로 |
| 공유 데이터 추적 | 예 | 증명할 수 있는 것만 |
| 일시 멈춤 | 추적 중 멈춤 | 없음 |
| 코드에 대한 제약 | 없음 | 더 엄격한 규칙 |

## 레퍼런스

| 플래그 | 효과 |
|---|---|
| `-autofree` | 수집 대신 스코프 끝에 해제 삽입 |

## 연습 문제

1. 예제를 `-autofree`를 켜고 끄고 각각 빌드해 보고, 둘 다 같은 결과를 출력하는지 관찰해 보세요.
2. autofree가 두 곳에 저장된 배열을 따라갈 수 없는 이유를 설명해 보세요.

## Autofree

`-autofree`는 값의 수명이 끝나는 곳에 컴파일러가 `free` 호출을 삽입하므로, 컬렉터에 도달하는 객체가 줄어듭니다:

```v
fn build(n int) []int {
    mut data := []int{}
    for i in 0 .. n {
        data << i
    }
    return data
}

fn main() {
    result := build(4)
    println(result)
}

// v -autofree main.v
```
```output
[0, 1, 2, 3]
```

컴파일러는 죽었다고 증명할 수 있는 것을 해제하고 나머지는 GC에 맡기므로, autofree는 컬렉터를 없애는 스위치가 아니라 보완재입니다. 여전히 개발 진행 중(work-in-progress)으로 표시되어 있고, 기본 컬렉터가 안전한 선택으로 남습니다. `-manualfree`는 삽입된 해제를 끕니다. 빌드 단위로, 또는 `@[manualfree]`로 함수 단위로.

## 다음

[참조](ch04-04-references.md)
