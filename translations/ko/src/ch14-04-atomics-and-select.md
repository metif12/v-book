# Atomics and select

정수나 포인터 하나에는 잠금이 과합니다. `sync.stdatomic`은 고루틴 사이에서 안전한 아토믹 연산을 제공합니다:

```v
import sync.stdatomic

fn main() {
	mut counter := stdatomic.new_atomic(u64(0))
	counter.add(1)
	counter.add(1)
	println(counter.load())
	println(counter.compare_and_swap(2, 10))
	println(counter.load())
}
```
```output
2
true
10
```

## `select`

`select`는 여러 채널 연산을 동시에 기다렸다가 먼저 준비된 분기를 실행합니다. 타임아웃 분기는 기간으로 씁니다:

```v
import time

fn main() {
	ch := chan int{}
	select {
		x := <-ch {
			println('got ${x}')
		}
		50 * time.millisecond {
			println('timeout')
		}
	}
}
```
```output
timeout
```

`select`는 보내기도 할 수 있고, `else` 분기는 준비된 것이 없을 때 실행됩니다:

```v
fn main() {
	a := chan int{cap: 1}
	b := chan string{}
	select {
		a <- 42 {
			println('sent ${<-a}')
		}
		x := <-b {
			println('got ${x}')
		}
		else {
			println('nothing ready')
		}
	}
}
```
```output
sent 42
```
