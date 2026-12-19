# atomics و select

برای یک عدد صحیح یا اشاره‌گر، قفل سنگین‌تر از لازم است. `sync.stdatomic` عملیات اتمیک ارائه می‌دهد که بین goroutine ها امن‌اند:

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

`select` روی چند عملیات کانال به طور همزمان منتظر می‌ماند و شاخه‌ای را که اول آماده است اجرا می‌کند. شاخه timeout به صورت یک مدت نوشته می‌شود:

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

`select` می‌تواند ارسال هم بکند، و شاخه `else` وقتی هیچ چیزی آماده نیست اجرا می‌شود:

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
