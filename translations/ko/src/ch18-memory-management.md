# Chapter 18: 메모리 관리 심화

프로그램의 모든 값은 어딘가에 삽니다: 함수의 스택 프레임에, 또는 그것을 만든 프레임보다 오래 살 수 있는 힙에. 그 뒤에 힙 메모리를 누가 해제하는지 - 가비지 컬렉터, 컴파일러, 또는 여러분 - 가 이 장이 다루는 선택입니다. V의 기본 답은 거의 모든 프로그램에 통합니다; 이 장의 나머지는 다른 답이 필요할 때를 위한 것입니다.

## 기초

### 스택과 힙

지역 스칼라와 작은 struct는 스택에 삽니다. 값싼 연산입니다: 할당은 스택 포인터를 옮기는 것이고, 해제는 함수가 반환될 때 자동으로 일어납니다.

힙 메모리는 다릅니다. 필요에 따라 할당되고, 포인터를 통해 공유되며, 따로 해제됩니다. 문자열, 배열, 맵은 힙 기반이고, 주소가 함수 밖으로 도피하는 struct는 컴파일러가 힙으로 승격합니다.

그래서 두 그룹의 복사 동작이 다릅니다:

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
    println('a.x = ${a.x}, b.x = ${b.x}')

    mut xs := [1, 2, 3]
    mut ys := xs
    ys[0] = 99
    println(xs)
    println(ys)
}
```
```output
a.x = 1, b.x = 99
[99, 2, 3]
[99, 2, 3]
```

struct는 값입니다: `b := a`가 그것을 복사하므로 `a`는 그대로입니다. 배열 변수는 공유 버퍼를 가리키는 작은 헤더입니다: `ys := xs`가 헤더를 복사하므로 두 이름이 같은 원소를 봅니다. 독립적인 배열을 원하면 `.clone()`을 쓰세요.

### 기본 가비지 컬렉터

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

### 컬렉터 끄기: `-gc none`

`-gc none`은 컬렉터를 완전히 비활성화합니다. 직접 해제하거나 프로세스가 끝날 때까지 메모리는 할당된 채로 남습니다:

```v
fn main() {
    mut data := []int{len: 1000, init: 0}
    for i in 0 .. 1000 {
        data[i] = i * 2
    }
    println(data[500])
    unsafe {
        data.free()
    }
}
```
```output
1000
```

짧게 사는 도구 - 컴파일러, 변환기, 스크립트 - 에는 종종 이득입니다: 추적도, 일시 멈춤도 없고, 운영체제가 종료 시 전부 회수합니다. 오래 도는 프로그램에는 조심해서 해제하지 않는 한 누수입니다.

`free()`는 포인터와 내장 컨테이너에 동작합니다. `unsafe` 블록에 속하며 - 밖에서 호출하면 컴파일러가 경고합니다:

```bash
v -gc none main.v
```

### Autofree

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

### 아레나 할당: `-prealloc`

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

## 더 깊이 들어가기

### VGC: V 자체 컬렉터

V는 V로 작성된 자체 컬렉터도 제공합니다: `-gc vgc`. 병렬 마킹과 크기 클래스 할당을 갖춘 동시 삼색 마크 앤 스윕 컬렉터이고, V 코드에 작은 플랫폼 헤더 하나를 더한 것이라 크로스 컴파일에서도 동작합니다. 명시적으로 선택합니다:

```v
fn main() {
    $if vgc ? {
        println('using VGC')
    } $else {
        println('using another mode')
    }
}
```
```output
using another mode
```

Boehm이 여전히 기본이고, `-gc vgc`는 선택 사항입니다. 사용 가능한 모드는 레퍼런스에 나열되어 있습니다.

### 소유권 검사: `-ownership`

V에는 Rust에서 영감을 받은 선택적 소유권 시스템이 있어 이동 후 사용을 컴파일 시점에 잡습니다. 기본적으로 꺼져 있고 `-ownership`으로 켭니다. 소유된 값 - `.to_owned()`나 `.clone()`으로 만든 문자열, 그리고 소유 필드를 담은 집합체 - 을 추적하고, 이동된 뒤의 사용을 거부합니다:

```v ignore
fn main() {
    s1 := 'hello'.to_owned()
    s2 := s1          // s1 is moved into s2
    println(s1)       // error: use of moved value: `s1`
}
```

소유 값을 대입하면 이동합니다; 함수에 값으로 넘겨도 이동합니다. `.clone()`은 대신 독립적인 복사본을 만들고, `&`는 이동 없이 빌립니다:

```v
fn length(s &string) int {
    return s.len
}

fn main() {
    s := 'hello'
    n := length(&s)
    println(n)
    println(s)
}
```
```output
5
hello
```

소유권 모드는 `ownership` 컴파일 시점 플래그를 정의하므로, 코드가 적응할 수 있습니다:

```v
fn main() {
    $if ownership ? {
        println('ownership checking on')
    } $else {
        println('ownership checking off')
    }
}
```
```output
ownership checking off
```

컬렉터를 대체하는 것이 아니라 검사기입니다: 프로그램은 `-ownership`과 아무 GC 모드로 빌드할 수 있습니다. 이미 동작하는 프로그램에 실행하고 보고되는 것을 고치세요 - 아니면 끄세요, 대부분의 프로그램이 그럽니다.

### Struct 레이아웃: `sizeof`, 패킹, 힙 배치

`sizeof`와 `__offsetof`는 컴파일러가 타입에 대해 내린 결정을 노출합니다:

```v
struct Mixed {
    a u8
    b int
    c f64
}

fn main() {
    println(sizeof(int))
    println(sizeof(u8))
    println(sizeof(bool))
    println(sizeof(f64))
    println(sizeof(string))
    println(sizeof([]int))
    println(sizeof(Mixed))
    println(__offsetof(Mixed, a))
    println(__offsetof(Mixed, b))
    println(__offsetof(Mixed, c))
}
```
```output
8
1
1
8
24
48
24
0
8
16
```

이 숫자들은 64비트 빌드 기준입니다. struct는 각 필드가 정렬된 오프셋에서 시작하도록 패딩되므로 `Mixed`가 필드 크기의 합보다 큽니다. `@[packed]`는 크기가 속도보다 중요할 때 패딩을 없앱니다:

```v
@[packed]
struct Packed {
    a u8
    b int
}

struct Normal {
    a u8
    b int
}

fn main() {
    println(sizeof(Packed))
    println(sizeof(Normal))
}
```
```output
9
16
```

`@[heap]`은 반대 방향입니다: struct를 항상 힙에 할당하라고 컴파일러에 알려 주며, 그에 대한 참조가 그것을 만든 함수보다 오래 살아야 할 때 중요합니다:

```v
@[heap]
struct Node {
mut:
    value int
}

fn make_node(value int) &Node {
    return &Node{value: value}
}

fn main() {
    node := make_node(7)
    println(node.value)
}
```
```output
7
```

### Struct of arrays: `@[soa]`

필드 단위로 훑는 데이터 - 입자, 엔티티, 표의 열 - 에 대해서는 struct의 배열이 캐시를 낭비합니다: 모든 원소가 자기 필드를 전부 끌고 다니기 때문입니다. `@[soa]`는 C 백엔드가 struct를 위한 짝 struct-of-arrays 타입을 생성하게 합니다: 필드마다 배열 하나, 그리고 `len`과 `cap`, `_new`, `_push`, `_get`, `_free` 및 관련 헬퍼들. 짝 타입은 C 수준 타입이므로, C 인터롭을 통해 접근합니다:

```v
@[soa]
struct Particle {
    id   int
    name string
}

@[typedef]
struct C.Particle_SOA {
    len  int
    cap  int
    id   &int
    name &string
}

fn C.Particle_SOA_new(int, int) C.Particle_SOA
fn C.Particle_SOA_push(&C.Particle_SOA, Particle)
fn C.Particle_SOA_get(C.Particle_SOA, int) Particle
fn C.Particle_SOA_free(&C.Particle_SOA)

fn main() {
    mut soa := C.Particle_SOA_new(0, 2)
    for i in 0 .. 5 {
        C.Particle_SOA_push(&soa, Particle{id: i * 10, name: 'p' + i.str()})
    }
    last := C.Particle_SOA_get(soa, 4)
    println('${soa.len}:${soa.cap}:${last.id}:${last.name}')
    C.Particle_SOA_free(&soa)
    println('${soa.len}:${soa.cap}')
}
```
```output
5:8:40:p4
0:0
```

모든 `id`를 순회하면 `id` 배열만 건드립니다 - 그것이 이 레이아웃의 핵심입니다.

## 흔한 실수

| 실수 | 무슨 일이 일어나는가 | 해결 |
|---|---|---|
| `byte` 사용 | `byte(65)`는 `unknown function: byte` | `u8` 사용; `sizeof(u8) == 1` |
| 오래 도는 프로그램에서 `-gc none` | 메모리가 끝없이 자람 | 컬렉터를 유지하거나 `-autofree` 사용, 또는 수동 해제 |
| 서버에서 `-prealloc` | 아레나는 요청별이 아니라 일괄 해제됨 | 컬렉터 또는 `arena` 스코프 아레나 사용 |
| `-ownership`에서 소유 문자열을 두 번 넘기기 | 컴파일 에러: 이동된 값 사용 | `.clone()` 또는 `&s` 넘기기 |
| `free()` 뒤에 값 사용 | 정의되지 않은 동작 - 메모리가 재사용될 수 있음 | 더 이상 쓰지 않는 것만 해제 |
| `[]int` 대입이 복사한다 기대 | 두 이름이 버퍼를 공유 | `.clone()` 호출 |
| 주소를 안정적이라고 출력 | 실행과 빌드마다 바뀜 | 출력된 주소를 절대 비교하지 말 것 |

## 레퍼런스

### 컬렉터와 메모리 플래그

| 플래그 | 효과 |
|---|---|
| (기본) / `-gc boehm` | Boehm 보수적 컬렉터 |
| `-gc boehm_full`, `-gc boehm_incr` | 전체 / 점진적-세대별 수집 |
| `-gc boehm_full_opt`, `-gc boehm_incr_opt` | 두 가지의 최적화된 변형 |
| `-gc boehm_leak` | `gc_check_leaks()`를 위한 누수 탐지 모드 |
| `-gc none` | 컬렉터 없음; 수동으로 해제하거나 OS가 정리하게 두기 |
| `-gc vgc` | V 자체의 동시 마크 앤 스윕 컬렉터 |
| `-autofree` | 값이 죽는 곳에 해제 삽입 |
| `-manualfree` | 삽입하지 않음 |
| `-prealloc` | 짧게 사는 배치 프로그램을 위한 아레나 할당 |
| `-ownership` | 컴파일 시점 이동/빌림 검사 |
| `-race` | 레이스 검출기; GC 없이, `-prealloc` 없이 사용 |

### 할당 어트리뷰트

| 어트리뷰트 | 효과 |
|---|---|
| `@[heap]` | struct를 항상 힙에 할당 |
| `@[packed]` | 필드 사이 패딩 제거 |
| `@[soa]` | struct-of-arrays 짝 타입 생성 |

### 런타임 함수

| 함수 | 의미 |
|---|---|
| `gc_collect()` | 지금 수집 실행 (컬렉터가 있다면) |
| `gc_heap_usage()` | `GCHeapUsage{heap_size, free_bytes, total_bytes, unmapped_bytes, bytes_since_gc}` |
| `gc_memory_use()` | 현재 사용 중인 할당 블록의 바이트 |
| `gc_check_leaks()` | `-gc boehm_leak`에서 누수 보고; 아니면 아무것도 하지 않음 |
| `free(ptr)` | 포인터 해제 (`unsafe` 안) |
| `container.free()` | 배열, 맵, 문자열 해제 (`unsafe` 안) |

### 컴파일 시점 조건

| 조건 | 참일 때 |
|---|---|
| `prealloc` | `-prealloc`으로 빌드됨 |
| `autofree` | `-autofree`로 빌드됨 |
| `ownership ?` | `-ownership`으로 빌드됨 |
| `gcboehm` | Boehm 사용 중 |
| `vgc ?` | VGC 사용 중 |

## 연습 문제

1. 힙 사용 예제를 기본 GC와 `-gc none`으로 실행하고 각 불리언을 설명해 보세요.
2. 문자열 필드를 가진 struct를 작성하고, `-ownership`에서 함수에 두 번 값으로 넘긴 뒤, 에러를 읽고 `&` 매개변수로 고쳐 보세요.
3. `u8`과 `int`를 담은 struct에 `@[packed]`를 추가하고 `sizeof`를 있을 때와 없을 때로 비교해 보세요.

## 다음

[Chapter 19: 도구](ch19-tooling.md)
