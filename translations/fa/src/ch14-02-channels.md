# کانال‌ها

کانال یک لوله نوع‌دار بین goroutine ها است. ارسال از `<-` در سمت چپ استفاده می‌کند، دریافت از آن در سمت راست:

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

`chan int{}` بدون بافر است: ارسال تا وقتی کسی دریافت نکند مسدود می‌شود. `chan int{cap: 2}` جا برای دو مقدار دارد، بنابراین ارسال‌های بالا مسدود نمی‌شوند. این روش کلاسیک تحویل کار به goroutine دیگر است:

```v
fn main() {
	ch := chan int{}
	go fn (ch chan int) {
		ch <- 42
	}(ch)
	println(<-ch)
}
```

goroutine اصلی روی `<-ch` مسدود می‌ماند تا فرستنده ۴۲ را در آن بگذارد.

## بستن یک کانال

`close()` می‌گوید دیگر مقداری ارسال نخواهد شد. دریافت از کانال بسته مقدار صفر عنصر را برمی‌گرداند، و شاخه `or` به شما می‌گوید کانال بسته شد به جای اینکه مقدار واقعی برسد:

```v
fn main() {
	ch := chan int{cap: 2}
	ch <- 1
	ch <- 2
	ch.close()
	for {
		x := <-ch or { break }
		println(x)
	}
	println('channel closed')
}
```
```output
1
2
channel closed
```

همین الگوی `for` + `or { break }` روش تخلیه یک کانال در V است: شکل `for x in ch` وجود ندارد.

## ارسال و دریافت غیرمسدودکننده

`try_push` و `try_pop` هرگز مسدود نمی‌شوند. یک enum برمی‌گردانند: `.success` وقتی عملیات انجام شد، `.not_ready` وقتی کانال همین حالا نمی‌تواند مقداری را بپذیرد یا بدهد:

```v
fn main() {
	ch := chan int{cap: 1}
	println(ch.try_push(7))
	println(ch.try_push(8))
	mut out := 0
	println(ch.try_pop(mut out))
	println(out)
}
```
```output
success
not_ready
success
7
```

## استخر کارگر

دو goroutine که از یک کانال می‌خوانند یک worker pool می‌سازند: هر کار به هر کارگری که آزاد باشد می‌رسد و نتایج از کانال دوم برمی‌گردند. وقتی کانال کارها بسته شود، دریافت با `or { break }` هر دو کارگر را تمام می‌کند:

```v
fn worker(jobs chan int, results chan int) {
	for {
		job := <-jobs or { break }
		results <- job * job
	}
}

fn main() {
	jobs := chan int{cap: 4}
	results := chan int{cap: 4}
	for _ in 0 .. 2 {
		go worker(jobs, results)
	}
	for j in 0 .. 4 {
		jobs <- j
	}
	jobs.close()
	mut squares := []int{}
	for _ in 0 .. 4 {
		squares << <-results
	}
	squares.sort()
	println(squares)
}
```
```output
[0, 1, 4, 9]
```

اینکه کدام کارگر کدام کار را انجام دهد بین اجراها فرق می‌کند، برای همین نتایج قبل از چاپ مرتب می‌شوند. آنچه ثابت است تعداد است: هر کار دقیقاً یک بار انجام می‌شود.
