# 가비지 컬렉션

모든 힙 할당에는 그것을 해제할 누군가가 필요합니다. V의 기본 답은 가비지
컬렉터입니다: 더 이상 아무것도 가리키지 않는 메모리를 찾아 회수합니다.
대부분의 프로그램은 그 기본값을 유지하고 신경 쓰지 않습니다.

## 기본 컬렉터

다른 모드를 요청하지 않는 한 V는 Boehm-Demers-Weiser 보수적 가비지 컬렉터를
사용합니다. "보수적"이라는 것은 포인터처럼 보이는 것은 무엇이든 포인터로
취급한다는 뜻입니다: 객체를 필요보다 조금 더 오래 살려 둘 수는 있지만,
여전히 도달 가능한 객체를 해제하는 일은 없습니다.

```v
fn main() {
    mut names := []string{}
    for i in 0 .. 100 {
        names << 'name ${i}'
    }
    println(names.len)
}
```
```output
100
```

이 때문에 `free()`를 호출할 일은 없습니다. 대가는 추적에 드는 약간의 CPU와,
원하는 때보다 늦게 반환될 수 있는 메모리입니다.

## 모드 고르기

| 모드 | 플래그 | 누가 해제 | 적합한 곳 |
|---|---|---|---|
| Boehm GC (기본) | `-gc boehm` 또는 아무것도 안 함 | 컬렉터 | 일반 프로그램, 서버, 오래 도는 모든 것 |
| 컬렉터 없음 | `-gc none` | 직접, 또는 종료 시 OS | 짧게 사는 도구, 컴파일러, 배치 작업 |
| 아레나 | `-prealloc` | 종료 시 한꺼번에 | 일회성, 단일 스레드 배치 작업 |
| Autofree | `-autofree` | 컴파일러가 해제문 삽입 | 컬렉터를 실행할 수 없는 프로그램 |

## -gc none

```bash
v -gc none main.v
```

아무것도 수집되지 않습니다. 직접 해제하거나 프로세스가 종료될 때까지 메모리가
남습니다. 한 번 돌고 끝나는 도구 - 컴파일러, 변환기, 스크립트 - 에는 종종
큰 이득입니다: 추적도, 일시 멈춤도 없고, 운영체제가 종료 시 전부 회수합니다.

포기하는 것: 참조 순환이 새고, 직접 `unsafe { ptr.free() }`로 해제하지 않으면
오래 도는 프로그램은 끝없이 자랍니다
([메모리 관리](ch04-ownership-and-memory.md) 참조).

## -prealloc

```bash
v -prealloc main.v
```

할당이 큰 아레나에서 나오고, 프로세스가 종료될 때 전부 해제됩니다. 짧게 사는,
단일 스레드, 배치 스타일 프로그램에 어울립니다 - 서버에는 아닙니다.

## -autofree

값이 더 이상 쓰이지 않는 곳에 컴파일러가 해제문을 삽입합니다. 컬렉터보다
엄격합니다: 컴파일러가 따라갈 수 없는 방식으로 값을 공유하면 새게 두지 않고
거부합니다. [Autofree](ch04-03-autofree.md)에서 다룹니다.

## 0.5.x의 새로운 것

V 0.5.2는 알아 둘 만한 메모리 기능 두 가지를 추가했습니다:

- **VGC** - V로 작성된(Go에서 번역된) 동시 삼색 마크 앤 스윕 컬렉터로, 위의 고전적인 모드들과 함께 쓸 수 있습니다.
- **`-ownership`** - 이동된 뒤에 값을 사용하는 것을 거부하는 선택적 컴파일 시점 검사기:

```bash
v -ownership file.v
```

```v ignore
fn main() {
    s1 := 'hello'.to_owned()
    s2 := s1          // s1 is moved into s2
    println(s1)       // error: use of moved value: `s1`
}
```

## 레이스 빌드

`-race`는 기본 컬렉터를 필요로 합니다: `-gc none`과 `-prealloc`은
ThreadSanitizer로부터 할당을 숨깁니다. 레이스 테스트하고 싶은 프로그램은
GC 아래에서 실행하는 프로그램입니다.

## 더 깊이 들어가기

- Boehm은 추적하는 동안 세상을 멈춥니다. 지연에 민감한 핫 루프는 할당을
  적게 해야 합니다. 그렇지 않으면 일시 멈춤이 꼬리 지연에 나타납니다.
- 메모리는 운영체제로 즉시 반환되지 않으므로, 스파이크 후에 프로세스의 RSS가
  높게 남을 수 있습니다. 컬렉터에서는 정상입니다.
- `v -stats run main.v`가 할당을 보고합니다 - 모드를 바꾸기 전에 측정하세요.

## 레퍼런스

| 플래그 | 효과 |
|---|---|
| (기본) / `-gc boehm` | Boehm 추적 컬렉터 |
| `-gc none` | 컬렉터 없음; 수동 또는 OS 정리 |
| `-prealloc` | 아레나 할당, 종료 시 해제 |
| `-autofree` | 컴파일러가 삽입한 해제 |
| `-ownership` | 컴파일 시점 이동 검사 (컬렉터가 아님) |
| `-race` | 레이스 검출기; 기본 컬렉터 필요 |

## 연습 문제

1. 같은 프로그램을 기본 GC와 `-gc none`으로 빌드하고 `v -stats run` 출력을 비교해 보세요.
2. 서버를 `-prealloc`으로 만들면 안 되는 이유를 설명해 보세요.
3. `-race`는 왜 `-gc none`과 함께 동작하지 않나요?

## 기본 가비지 컬렉터

기본적으로 V는 가비지 컬렉터를 함께 배포합니다: 더 이상 아무것도 가리키지 않는 힙 메모리가 대신 회수됩니다. 평소처럼 할당하고 `free`를 호출할 일이 없습니다:

```v
fn main() {
    mut names := []string{}
    for i in 0 .. 100 {
        names << 'name ${i}'
    }
    println(names.len)
}
```
```output
100
```

기본 컬렉터는 Boehm-Demers-Weiser 컬렉터(`-gc boehm`)입니다. 프로그램이 여전히 도달할 수 있는 것을 추적하고 나머지를 회수합니다: 아무것도 가리키지 않는 메모리는 해제되고, 여전히 도달 가능한 메모리는 - 엄밀히 필요보다 조금 오래 유지되더라도 - 유지됩니다.

컬렉터에게 무엇을 하는지 물을 수 있습니다. `gc_heap_usage()`는 `GCHeapUsage` struct를 반환하고 `gc_memory_use()`는 사용 중인 바이트를 반환합니다:

```v
fn main() {
    mut data := []int{len: 1000, init: 1}
    data << 2
    usage := gc_heap_usage()
    println(usage.heap_size > 0)
    println(usage.total_bytes > 0)
    println(gc_memory_use() > 0)
    gc_collect()
    println(data.len)
}
```
```output
true
true
true
1001
```

같은 프로그램을 `-gc none`으로 컴파일하면 `false`를 세 번 출력합니다: 컬렉터가 없으면 보고할 것도 없습니다.

## 아레나 할당: `-prealloc`

`-prealloc`은 큰 아레나에서 할당하고 그것들을 한꺼번에 해제합니다. 짧게 사는, 단일 스레드, 배치 스타일 프로그램을 겨냥합니다 - `-gc none`과 같은 틈새이지만 수동 해제가 없습니다:

```v
fn main() {
    $if prealloc {
        println('arena allocation')
    } $else {
        println('default allocation')
    }
}
```
```output
default allocation
```

`v -prealloc run main.v`는 `arena allocation`을 출력합니다. `$if prealloc` 조건으로 라이브러리 코드가 모드에 적응할 수 있습니다.

프로그램 안의 스코프 아레나에는 `arena` 모듈을 임포트하세요. 아레나가 스레드에 푸시되어 있는 동안, 그 스레드의 할당은 아레나에서 나오고 함께 해제됩니다:

```v
import arena

fn main() {
    mut a := arena.new()
    mut results := []string{}
    for i in 0 .. 3 {
        a.push()
        s := 'iteration ${i}: ' + 'x'.repeat(i)
        a.pop()
        results << s.clone()
        a.reset()
    }
    a.free()
    println(results)
}
```
```output
['iteration 0: ', 'iteration 1: x', 'iteration 2: xx']
```

`clone()`은 `reset()`이 메모리를 재사용하기 전에 각 결과를 아레나 밖으로 복사합니다. 아레나는 `-gc none`으로 빌드한 오래 도는 프로그램에서 메모리를 유계로 유지합니다.

## 다음

[Autofree](ch04-03-autofree.md)
