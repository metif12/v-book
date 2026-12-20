# العمليات الذرية و select

لعدد صحيح أو مؤشر واحد، القفل أثقل من اللازم. `sync.stdatomic`
يوفر عمليات ذرية آمنة عبر goroutines:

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

`select` ينتظر على عدة عمليات قناة في وقت واحد ويشغّل الفرع الجاهز
أولاً. فرع المهلة يُكتب كمدة زمنية:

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

`select` يمكنه الإرسال أيضاً، وفرع `else` يعمل عندما لا شيء جاهز:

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
