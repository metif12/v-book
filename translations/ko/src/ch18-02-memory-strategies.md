# Memory Strategies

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
