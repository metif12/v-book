# Starting Tasks

함수 호출 앞에 `go`를 두면 그 호출이 프로그램의 나머지와 동시에 실행됩니다:

```v
fn worker(id int) {
	println('worker ${id}')
}

fn main() {
	for i in 0 .. 3 {
		go worker(i)
	}
	println('main done')
}
```

`go`는 즉시 반환합니다. 위의 줄 순서는 고정되어 있지 않고, 워커가 아무것도 출력하기 전에 프로그램이 끝날 수도 있습니다. 그것이 고루틴의 핵심입니다: 그것은 독립적인 작업이지, 믿고 기댈 수 있는 함수 호출이 아닙니다.

`go` 호출은 반환 값을 버립니다. 결과가 필요하면 `spawn`을 쓰세요.

## `spawn`으로 작업 하나 합류시키기

`spawn`도 함수를 시작하지만, 스레드 핸들을 반환합니다. 핸들에 `wait()`를 호출하면 함수가 끝날 때까지 블록하고, 반환 값을 돌려줍니다:

```v
fn square(n int) int {
	return n * n
}

fn main() {
	t := spawn square(6)
	println(t.wait())
}
```
```output
36
```

`wait()`는 핸들마다 한 번만 호출할 수 있고(두 번째 호출은 런타임에 실패합니다), 백그라운드 작업을 합류된 작업으로 바꾸는 것이 바로 이것입니다. 클로저도 동작합니다:

```v
fn main() {
	t := spawn fn () int {
		return 6 * 7
	}()
	println(t.wait())
}
```
```output
42
```

## `sync.WaitGroup`으로 그룹 기다리기

여러 고루틴이 모두 끝나야 프로그램이 계속할 수 있을 때는 `sync.WaitGroup`을 쓰세요. 각 작업을 시작하기 전에 카운터에 1을 더하고, 작업이 끝나면 완료를 표시하고, 카운터가 0이 될 때까지 기다립니다:

```v
import sync

fn worker(id int, mut wg sync.WaitGroup) {
	defer {
		wg.done()
	}
	println('worker ${id} done')
}

fn main() {
	mut wg := sync.new_waitgroup()
	for i in 0 .. 3 {
		wg.add(1)
		go worker(i, mut wg)
	}
	wg.wait()
	println('all workers finished')
}
```

`defer`는 워커가 `return`으로 일찍 끝나도 `done()`을 보장합니다. `wait`가 시작된 뒤 `add`를 호출하는 것은 버그입니다: 새 작업이 아직 실행 중인데 wait가 반환될 수 있습니다.
