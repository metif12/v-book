# Atomics and select

ایک انٹیجر یا پوائنٹر کے لیے لاک ضرورت سے بھاری ہے۔ `sync.stdatomic`
ایٹومک عمل مہیا کرتا ہے جو گورٹینز کے درمیان محفوظ ہیں:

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

`select` ایک ساتھ کئی چینل عملوں کا انتظار کرتا ہے اور وہ شاخ چلاتا ہے جو
پہلے تیار ہو۔ ٹائم آؤٹ شاخ دورانیے کے طور پر لکھی جاتی ہے:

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

`select` بھیج بھی سکتا ہے، اور جب کچھ تیار نہ ہو تو `else` شاخ چلتی ہے:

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
