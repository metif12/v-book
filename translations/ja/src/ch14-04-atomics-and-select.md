# Atomics and select

1つの整数やポインタには、ロックは必要以上に重いです。`sync.stdatomic`はgoroutine間で安全なアトミック操作を提供します：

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

`select`は複数のチャネル操作を一度に待ち、最初に準備できた分岐を実行します。タイムアウトの分岐は時間で書きます：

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

`select`は送信もでき、何も準備できていないときは`else`分岐が走ります：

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
