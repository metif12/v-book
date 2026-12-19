# Atomics and select

একটি ইন্টিজার বা pointer-এর জন্য লক প্রয়োজনের চেয়ে ভারী। `sync.stdatomic` goroutine জুড়ে নিরাপদ atomic অপারেশন দেয়:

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

`select` একসাথে কয়েকটি channel অপারেশনের জন্য অপেক্ষা করে আর যে শাখা আগে প্রস্তুত হয় তা চালায়। টাইমআউট শাখা লেখা হয় একটি duration হিসেবে:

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

`select` পাঠাতেও পারে, আর কিছু প্রস্তুত না থাকলে `else` শাখা চলে:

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
