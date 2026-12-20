# Атомарные операции и select

Для одного целого или указателя блокировка тяжелее, чем нужно. `sync.stdatomic`
предоставляет атомарные операции, безопасные между горутинами:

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

`select` ждёт несколько операций с каналами сразу и выполняет ветвь, которая
готова первой. Ветвь таймаута записывается как длительность:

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

`select` также может отправлять, а ветвь `else` выполняется, когда ничего не готово:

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
