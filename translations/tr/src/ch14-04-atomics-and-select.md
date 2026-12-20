# Atomikler ve select

Tek bir tamsayı ya da pointer için bir kilit gereğinden ağırdır. `sync.stdatomic` goroutine'ler arasında güvenli atomik işlemler sağlar:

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

`select` aynı anda birkaç kanal işlemini bekler ve ilk hazır olan dalı çalıştırır. Bir zaman aşımı dalı bir süre olarak yazılır:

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

`select` gönderme de yapabilir ve hiçbir şey hazır değilken bir `else` dalı çalışır:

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
