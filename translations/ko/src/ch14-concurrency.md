# Chapter 14: 동시성

대부분의 프로그램은 기다리며 시간을 보냅니다: 디스크, 네트워크 응답, 긴 계산을 기다립니다. 동시성은 그 기다림 동안 프로그램이 다른 일을 하게 해 줍니다. V는 이를 위한 세 가지 도구를 줍니다:

- `go`는 함수를 백그라운드에서 시작하고 잊어버립니다.
- `spawn`은 함수를 백그라운드에서 시작하고 기다릴 수 있는 핸들을 돌려줍니다.
- 채널과 `sync` 모듈은 실행 중인 조각들 사이로 값을 옮기고, 공유하는 메모리를 보호합니다.

이 장은 단순한 형태에서 시작해, 동시적 프로그램이 올바른지 아니면 그저 운이 좋은지를 결정하는 세부 사항으로 끝납니다.


## In this chapter

- [Starting Tasks](ch14-01-starting-tasks.md)
- [Channels](ch14-02-channels.md)
- [Shared State and Locks](ch14-03-shared-state-and-locks.md)
- [Atomics and select](ch14-04-atomics-and-select.md)
- [Structured Concurrency](ch14-05-structured-concurrency.md)

## 더 깊이 들어가기

### 채널을 닫는다는 것의 진짜 의미

`close()` 후에는 버퍼가 빌 때까지 받기가 영값으로 계속 성공하고, 그다음에는 즉시 영값을 반환합니다. `or` 분기가 그것을 감지하는 방법입니다:

```v
fn main() {
	ch := chan int{cap: 1}
	ch.close()
	x := <-ch
	println('received ${x}')
	println('closed: ${ch.closed}')
}
```
```output
received 0
closed: true
```

닫힌 채널에 보내는 것은 런타임 패닉입니다(`V panic: push on closed channel`). 보내는 쪽이 닫는 쪽과 경쟁할 수 있을 때는 보내기의 `or` 형태를 쓰세요:

```v
fn main() {
	ch := chan int{cap: 1}
	ch.close()
	ch <- 1 or { println('send failed: ${err}') }
	println('still running')
}
```
```output
send failed: channel closed
still running
```

`ch.closed`는 읽을 수 있는 속성이고, `ch.len`은 버퍼에 몇 개의 값이 있는지 알려 줍니다.

`close()`는 에러를 받을 수도 있습니다. 받는 쪽은 그것을 `or` 분기에서 보게 되고, 덕분에 채널이 생산자가 멈춘 이유를 보고하는 통로가 됩니다:

```v
fn main() {
	ch := chan int{cap: 2}
	ch <- 1
	ch.close(error('producer finished'))
	for {
		x := <-ch or {
			println('stopped: ${err}')
			break
		}
		println(x)
	}
}
```
```output
1
stopped: producer finished
```

### 알아 둘 채널 규칙

V 채널은 양방향입니다. 보내기 전용이나 받기 전용 채널 타입이 없으므로, 이 코드는 컴파일되지 않습니다:

```v ignore
fn sender(ch chan<- int) {
	ch <- 42
}

fn receiver(ch <-chan int) {
	println(<-ch)
}
```

채널은 또한 반복 가능하지 않습니다. 이것은 컴파일 에러입니다:

```v ignore
fn main() {
	ch := chan int{}
	for x in ch {
		println(x)
	}
}
```

대신 `for { x := <-ch or { break } }`를 쓰세요. 채널은 struct와 함수 값까지 실을 수 있습니다:

```v
fn main() {
	ch := chan fn (){cap: 1}
	ch <- fn () {
		println('called from a channel')
	}
	f := <-ch
	f()
}
```
```output
called from a channel
```

### 클로저는 명시적으로 캡처한다

클로저는 사용하는 모든 바깥 변수를 대괄호에 나열해야 합니다. 컴파일러는 암묵적 캡처를 거부합니다:

```v ignore
fn main() {
	msg := 'hello'
	f := fn () {
		println(msg) // error: `msg` must be explicitly listed as inherited variable
	}
	f()
}
```

해결책은 `fn [msg] () {`입니다. 루프 안에서는 반복마다 복사본 하나를 얻기 위해 루프 변수를 캡처하세요:

```v
fn main() {
	mut fns := []fn ()
	for i in 0 .. 3 {
		fns << fn [i] () {
			println(i)
		}
	}
	for f in fns {
		f()
	}
}
```
```output
0
1
2
```

목록에서 `i`를 캡처하면 각 클로저가 자기 복사본을 가지므로, 세 함수가 `0 1 2`를 출력합니다.

### `go`, `spawn`과 메서드 리시버

`go`와 `spawn`은 함수와 메서드에 동작하지만, `mut` 값 리시버를 가진 메서드는 이런 방식으로 시작할 수 없습니다:

```v ignore
struct Counter {
mut:
	n int
}

fn (mut c Counter) inc() {
	c.n++
}

fn main() {
	mut c := Counter{}
	go c.inc() // error: method in `spawn` statement cannot have non-reference mutable receiver
}
```

참조 리시버(`fn (c &Counter) read()`)를 쓰거나 데이터를 명시적으로 넘기세요. `go` 호출은 반환 값도 조용히 버립니다; 그것을 유지하는 형태는 `spawn`입니다:

```v
fn work() int {
	return 1
}

fn main() {
	go work() // the 1 is thrown away
	t := spawn work()
	println(t.wait())
}
```

### 프로세스는 `main`과 함께 끝난다

`main`이 반환하면, 고루틴이 아직 실행 중이어도 프로세스가 종료됩니다:

```v
import time

fn main() {
	go fn () {
		time.sleep(5 * time.second)
		println('never printed')
	}()
	println('main returns now')
}
```

그래서 `WaitGroup.wait()`나 `handle.wait()`가 중요합니다: 합류하지 않으면 백그라운드 작업이 일 도중에 죽을 수 있습니다.

### 워커 풀

채널과 WaitGroup을 합치면 표준 워커 풀이 됩니다: 생산자가 작업을 보내고, 워커가 그것을 소비하며, 작업 채널을 닫으면 워커들이 끝납니다.

```v
import sync

fn worker(jobs chan int, results chan int, mut wg sync.WaitGroup) {
	defer {
		wg.done()
	}
	for {
		job := <-jobs or { break }
		results <- job * job
	}
}

fn main() {
	jobs := chan int{cap: 10}
	results := chan int{cap: 10}
	mut wg := sync.new_waitgroup()
	for _ in 0 .. 3 {
		wg.add(1)
		go worker(jobs, results, mut wg)
	}
	for i in 1 .. 6 {
		jobs <- i
	}
	jobs.close()
	wg.wait()
	results.close()
	mut sum := 0
	for {
		r := <-results or { break }
		sum += r
	}
	println(sum)
}
```

합계는 항상 55(`1 + 4 + 9 + 16 + 25`)지만, 어느 워커가 어느 제곱을 계산하는지는 고정되어 있지 않습니다.

### 공유 변수와 클로저

`shared` 변수는 클로저로 캡처해 그 안에서 잠글 수 없습니다: 캡처가 그것을 복사하고, 복사본은 더 이상 공유되지 않기 때문입니다. 컴파일러는 `` `counter` must be declared as `shared` variable to be locked ``라고 말합니다. 공유 데이터를 `shared` 매개변수로 선언된 함수에 넘기거나, 고루틴 간 작업에는 뮤텍스로 보호되는 struct를 쓰세요.

### `goroutines` 모듈

표준 라이브러리에는 README에 실험적이라고 표시된 `goroutines` 모듈도 있습니다. Go 스타일 GMP 스케줄러(OS 스레드 위에 다중화된 고루틴)를 설명하며, `import goroutines`는 평범한 `go` 문법과 함께 컴파일됩니다. 실험적이므로, 이 장에서 보여 준 `go`와 `spawn` 형태가 믿고 기댈 것입니다.

### 레이스 찾기

지원되는 플랫폼에서는 `-race`로 컴파일해 ThreadSanitizer 아래에서 실행하세요:

```bash
v -race run main.v
```

레이스 빌드는 충돌하는 접근을 스택 트레이스와 함께 보고합니다. 더 느리고 메모리를 더 쓰며, 모든 타깃에서 쓸 수 있는 것은 아닙니다 - Windows에서 `v -race`는 지원되는 플랫폼 목록을 출력합니다. 기본 빌드가 아니라 CI에서 쓰세요.

## 흔한 실수

| 실수 | 무슨 일이 일어나는가 | 해결 |
|---|---|---|
| `main`이 `go`를 기다린다 기대 | 고루틴이 실행되기 전에 프로세스가 끝날 수 있음 | `sync.WaitGroup` 또는 `spawn(...).wait()` 사용 |
| 잠금 없이 공유 데이터 접촉 | 데이터 레이스: 결과가 타이밍에 달림 | `sync.Mutex`, 또는 `shared` + `lock`/`rlock` |
| 클로저에서 변수를 암묵적으로 캡처 | 컴파일 에러: 상속 변수로 명시적으로 나열해야 함 | `fn [x] () {` 작성 |
| `mut` 값 리시버에 `go c.inc()` | 컴파일 에러: 참조가 아닌 가변 리시버 | `&T` 리시버를 쓰거나 값을 넘기기 |
| `for x in ch` | 컴파일 에러: `chan T`를 인덱싱할 수 없음 | `for { x := <-ch or { break } }` |
| `chan<- int` / `<-chan int` | 컴파일 에러: 채널은 양방향 | 그냥 `chan T` 사용 |
| `or` 없이 닫힌 채널에 보내기 | 런타임 패닉: push on closed channel | `ch <- v or { ... }` |
| 복사된 `shared` 변수를 잠그기 | 컴파일 에러: 클로저 복사본은 공유가 아님 | `shared` 매개변수로 넘기거나 뮤텍스 사용 |

## 레퍼런스

| 연산 | 의미 |
|---|---|
| `go f()` | `f`를 동시에 시작하고 결과를 버림 |
| `t := spawn f()` | `f`를 시작하고 핸들 유지 |
| `t.wait()` | 끝날 때까지 블록하고 결과 반환 |
| `ch := chan T{}` | 버퍼 없는 채널 |
| `ch := chan T{cap: n}` | `n`개 값을 담을 수 있는 버퍼 채널 |
| `ch <- v` | 보내기 (가득 찼거나 버퍼가 없으면 블록) |
| `x := <-ch` | 받기 (비어 있으면 블록) |
| `x := <-ch or { ... }` | 받기, 닫힌 채널을 위한 분기 포함 |
| `ch <- v or { ... }` | 보내기, 닫힌 채널을 위한 분기 포함 |
| `ch.close()` | 더 이상 보내지 않음 |
| `ch.closed` / `ch.len` | 닫힘 여부 / 버퍼에 있는 값 |
| `ch.try_push(v)` / `ch.try_pop(mut x)` | 블록하지 않음, `.success` 또는 `.not_ready` 반환 |
| `select { ... }` | 첫 번째로 준비된 채널 연산이 이김 |
| `lock x { ... }` / `rlock x { ... }` | `shared` 변수에 독점 / 공유 접근 |

| `sync` 항목 | 용도 |
|---|---|
| `sync.WaitGroup` | 작업 그룹을 기다리기 |
| `sync.Mutex` | 한 번에 한 작성자 |
| `sync.RwMutex` | 여러 읽기 또는 한 쓰기 |
| `sync.Once` | 함수를 정확히 한 번 실행 |
| `sync.stdatomic` | 잠금 없는 정수 및 포인터 연산 |

## 연습 문제

1. 각자 자신의 id를 출력하는 고루틴 세 개를 시작하고, `WaitGroup`으로 합류시킨 뒤 `done`을 출력해 보세요.
2. 채널 파이프라인을 만들어 보세요: 한 고루틴이 숫자 1부터 10을 보내고, 둘째가 제곱하고, main 고루틴이 결과를 합산합니다.
3. `sync.Mutex`를 가진 `Counter`를 작성하고, 각각 1000번씩 1을 더하는 고루틴 10개를 실행한 뒤 최종 값이 10000인지 확인해 보세요. 그다음 잠금을 제거하고 결과가 여전히 10000인지 보세요.

## 다음

[Chapter 15: Veb 웹 프레임워크](ch15-veb-web-framework.md)
