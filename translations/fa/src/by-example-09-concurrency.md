# همزمانی

goroutine ها، کانال‌ها و وضعیت مشترک. [همزمانی](ch14-concurrency.md) توضیح کامل و دام‌ها را دارد.

## یک goroutine و یک کانال

یک کانال آن دو را همگام می‌کند، پس خروجی قطعی است:

```v
fn worker(done chan bool) {
	println('worker done')
	done <- true
}

fn main() {
	done := chan bool{}
	go worker(done)
	_ := <-done
}
```
```output
worker done
```

## spawn و wait

`spawn` مقدار بازگشتی را نگه می‌دارد؛ `wait()` آن را جمع می‌کند:

```v
fn square(n int) int {
	return n * n
}

fn main() {
	t := spawn square(7)
	println(t.wait())
}
```
```output
49
```

## یک کانال بافردار

```v
fn main() {
	ch := chan int{cap: 2}
	ch <- 1
	ch <- 2
	println(<-ch)
	println(<-ch)
}
```
```output
1
2
```

## وضعیت مشترک و lock

```v
fn main() {
	shared total := 0
	lock total {
		total += 1
	}
	rlock total {
		println(total)
	}
}
```
```output
1
```

`lock` یک قفل نوشتن می‌گیرد و `rlock` یک قفل خواندن؛ کامپایلر لمس یک مقدار `shared` بیرون از یکی از آن‌ها را رد می‌کند.

## بعدی

بازگشت به [V با مثال](by-example-01-hello-world.md)، یا عمیق‌تر به [فصل ۱۴: همزمانی](ch14-concurrency.md).
