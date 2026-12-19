# Channels

Channel হল goroutine-দের মাঝে টাইপযুক্ত পাইপ। পাঠানোর সময় `<-` বাঁয়ে, গ্রহণের সময় ডানে:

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

`chan int{}` আনবাফার্ড: কেউ গ্রহণ না করা পর্যন্ত পাঠানো ব্লক করে। `chan int{cap: 2}`-এ দুটি মানের জায়গা, তাই উপরের পাঠানো ব্লক করে না। অন্য goroutine-কে কাজ দেওয়ার এটিই ক্লাসিক উপায়:

```v
fn main() {
	ch := chan int{}
	go fn (ch chan int) {
		ch <- 42
	}(ch)
	println(<-ch)
}
```

প্রেরক 42 না ঢোকানো পর্যন্ত main goroutine `<-ch`-এ ব্লক করে।

## Channel বন্ধ করা

`close()` বলে আর কোনো মান পাঠানো হবে না। বন্ধ channel থেকে গ্রহণ এলিমেন্টের শূন্য মান দেয়, আর `or` শাখা বলে দেয় আসল মান আসার বদলে channel বন্ধ হয়েছে:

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

এই `for` + `or { break }` প্যাটার্নই V-তে channel খালি করার উপায়: `for x in ch` রূপ নেই।

## নন-ব্লকিং পাঠানো আর গ্রহণ

`try_push` আর `try_pop` কখনো ব্লক করে না। তারা enum ফেরত দেয়: অপারেশন হলে `.success`, channel এখন মান নিতে বা দিতে না পারলে `.not_ready`:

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
