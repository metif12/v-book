# Stack, Heap and the Collector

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
