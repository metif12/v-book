# অধ্যায় 14: কনকারেন্সি

বেশিরভাগ প্রোগ্রাম সময় কাটায় অপেক্ষায়: ডিস্ক, নেটওয়ার্কের উত্তর, বা দীর্ঘ
হিসাবের জন্য। কনকারেন্সি সেই অপেক্ষার সময় প্রোগ্রামকে অন্য কাজ করতে দেয়।
V এর জন্য তিনটি হাতিয়ার দেয়:

- `go` ব্যাকগ্রাউন্ডে একটি ফাংশন শুরু করে আর তাকে ভুলে যায়।
- `spawn` ব্যাকগ্রাউন্ডে একটি ফাংশন শুরু করে আর এমন হ্যান্ডেল দেয় যার জন্য অপেক্ষা করা যায়।
- Channel আর `sync` module চলমান টুকরোগুলোর মাঝে মান পাঠায় আর তারা যে মেমোরি ভাগ করে তা সুরক্ষিত রাখে।

এই অধ্যায় সহজ রূপ দিয়ে শুরু হয় আর শেষ হয় সেই খুঁটিনাটিতে যা ঠিক করে একটি কনকারেন্ট প্রোগ্রাম সঠিক নাকি শুধু ভাগ্যবান।


## এই অধ্যায়ে

- [টাস্ক শুরু করা](ch14-01-starting-tasks.md)
- [চ্যানেল](ch14-02-channels.md)
- [শেয়ার্ড স্টেট ও লক](ch14-03-shared-state-and-locks.md)
- [অ্যাটমিক ও select](ch14-04-atomics-and-select.md)
- [স্ট্রাকচার্ড কনকারেন্সি](ch14-05-structured-concurrency.md)
- [কনকারেন্সি](ch14-06-by-example-concurrency.md)

## আরও গভীরে

### Channel বন্ধ করা আসলে কী করে

`close()`-এর পর বাফার খালি হওয়া পর্যন্ত গ্রহণ শূন্য মান দিয়ে সফল হতে থাকে, তারপর সাথে সাথে শূন্য মান ফেরত দেয়। `or` শাখাই তা ধরার উপায়:

```v
fn main() {
	ch := chan int{cap: 1}
	ch.close()
	x := <-ch
	println('received ${x}')
	println('closed: ${ch.closed}')
}
```
```output
received 0
closed: true
```

বন্ধ channel-এ পাঠানো রানটাইম প্যানিক (`V panic: push on closed
channel`)। প্রেরক কখনো বন্ধকারীর সাথে রেস করতে পারে, তখন পাঠানোর `or` রূপ ব্যবহার করুন:

```v
fn main() {
	ch := chan int{cap: 1}
	ch.close()
	ch <- 1 or { println('send failed: ${err}') }
	println('still running')
}
```
```output
send failed: channel closed
still running
```

`ch.closed` পাঠযোগ্য প্রপার্টি, আর `ch.len` বলে কত মান বাফারে আছে।

`close()` একটি এররও নিতে পারে। গ্রহণকারীরা তা `or` শাখায় দেখে, যা channel-কে প্রেরক কেন থেমেছে জানানোর উপায় বানায়:

```v
fn main() {
	ch := chan int{cap: 2}
	ch <- 1
	ch.close(error('producer finished'))
	for {
		x := <-ch or {
			println('stopped: ${err}')
			break
		}
		println(x)
	}
}
```
```output
1
stopped: producer finished
```

### জানার মতো channel নিয়ম

V channel দ্বিমুখী। শুধু-পাঠানো বা শুধু-গ্রহণের channel টাইপ নেই, তাই এটি কম্পাইল হয় না:

```v ignore
fn sender(ch chan<- int) {
	ch <- 42
}

fn receiver(ch <-chan int) {
	println(<-ch)
}
```

Channel ইটারেবলও নয়। এটি কম্পাইল এরর:

```v ignore
fn main() {
	ch := chan int{}
	for x in ch {
		println(x)
	}
}
```

বদলে `for { x := <-ch or { break } }` ব্যবহার করুন। Channel struct আর এমনকি ফাংশন মানও বহন করতে পারে:

```v
fn main() {
	ch := chan fn (){cap: 1}
	ch <- fn () {
		println('called from a channel')
	}
	f := <-ch
	f()
}
```
```output
called from a channel
```

### Closure স্পষ্টভাবে capture করে

Closure তার ব্যবহার করা প্রতিটি বাইরের ভেরিয়েবল বর্গাকার বন্ধনীতে তালিকাভুক্ত করবে। কম্পাইলার অন্তর্নিহিত capture প্রত্যাখ্যান করে:

```v ignore
fn main() {
	msg := 'hello'
	f := fn () {
		println(msg) // error: `msg` must be explicitly listed as inherited variable
	}
	f()
}
```

সমাধান `fn [msg] () {`। লুপের ভিতরে প্রতি ইটারেশনে একটি কপি পেতে লুপ ভেরিয়েবল capture করুন:

```v
fn main() {
	mut fns := []fn ()
	for i in 0 .. 3 {
		fns << fn [i] () {
			println(i)
		}
	}
	for f in fns {
		f()
	}
}
```
```output
0
1
2
```

তালিকায় `i` capture করলে প্রতিটি closure নিজের কপি পায়, তাই তিনটি ফাংশন `0 1 2` প্রিন্ট করে।

### `go`, `spawn` আর মেথড receiver

`go` আর `spawn` ফাংশন ও মেথডে কাজ করে, কিন্তু `mut` ভ্যালু receiver-ওয়ালা মেথড এভাবে শুরু করা যায় না:

```v ignore
struct Counter {
mut:
	n int
}

fn (mut c Counter) inc() {
	c.n++
}

fn main() {
	mut c := Counter{}
	go c.inc() // error: method in `spawn` statement cannot have non-reference mutable receiver
}
```

রেফারেন্স receiver (`fn (c &Counter) read()`) ব্যবহার করুন বা ডেটা স্পষ্টভাবে পাঠান। `go` কল রিটার্ন মানও নিঃশব্দে ফেলে দেয়; `spawn` রূপটি তা ধরে রাখে:

```v
fn work() int {
	return 1
}

fn main() {
	go work() // the 1 is thrown away
	t := spawn work()
	println(t.wait())
}
```

### প্রসেস `main`-এর সাথে শেষ হয়

`main` ফিরে এলে প্রসেস বেরিয়ে যায়, goroutine-রা এখনো চললেও:

```v
import time

fn main() {
	go fn () {
		time.sleep(5 * time.second)
		println('never printed')
	}()
	println('main returns now')
}
```

এজন্যই `WaitGroup.wait()` বা `handle.wait()` গুরুত্বপূর্ণ: যোগ না করলে ব্যাকগ্রাউন্ড কাজ তার কাজের মাঝপথে মারা যেতে পারে।

### Worker pool

Channel আর WaitGroup মিলে স্বাভাবিক worker pool হয়: প্রেরকরা কাজ পাঠায়, worker-রা তা গ্রহণ করে, আর কাজের channel বন্ধ করলে worker-রা শেষ হয়।

```v
import sync

fn worker(jobs chan int, results chan int, mut wg sync.WaitGroup) {
	defer {
		wg.done()
	}
	for {
		job := <-jobs or { break }
		results <- job * job
	}
}

fn main() {
	jobs := chan int{cap: 10}
	results := chan int{cap: 10}
	mut wg := sync.new_waitgroup()
	for _ in 0 .. 3 {
		wg.add(1)
		go worker(jobs, results, mut wg)
	}
	for i in 1 .. 6 {
		jobs <- i
	}
	jobs.close()
	wg.wait()
	results.close()
	mut sum := 0
	for {
		r := <-results or { break }
		sum += r
	}
	println(sum)
}
```

যোগফল সবসময় 55 (`1 + 4 + 9 + 16 + 25`), কিন্তু কোন worker কোন বর্গ হিসাব করবে তা নির্দিষ্ট নয়।

### Shared ভেরিয়েবল আর closure

`shared` ভেরিয়েবল closure-এ capture করে সেখানে লক করা যায় না: capture কপি করে, আর কপিটি আর shared নয়। কম্পাইলার বলে `` `counter` must be declared as `shared` variable to be locked ``। `shared` প্যারামিটার ঘোষিত ফাংশনে shared ডেটা পাঠান, বা goroutine জুড়ে কাজের জন্য mutex-সুরক্ষিত struct ব্যবহার করুন।

### `goroutines` module

স্ট্যান্ডার্ড লাইব্রেরিতে `goroutines` module-ও আছে, README-তে পরীক্ষামূলক চিহ্নিত। এটি Go-ধাঁচের GMP scheduler বর্ণনা করে (OS থ্রেডের উপর multiplexed goroutine), আর সাধারণ `go` সিনট্যাক্সের পাশাপাশি `import goroutines` কম্পাইল হয়। যেহেতু এটি পরীক্ষামূলক, এই অধ্যায়ে দেখানো `go` আর `spawn` রূপগুলোই ভরসার জিনিস।

### রেস খোঁজা

সমর্থিত প্ল্যাটফর্মে `-race` দিয়ে কম্পাইল করে ThreadSanitizer-এর নিচে চালান:

```bash
v -race run main.v
```

রেস বিল্ড স্ট্যাক ট্রেসসহ সংঘাতপূর্ণ অ্যাক্সেস রিপোর্ট করে। এগুলো ধীর আর বেশি মেমোরি নেয়, আর প্রতিটি টার্গেটে পাওয়া যায় না - Windows-এ `v -race` সমর্থিত প্ল্যাটফর্মের তালিকা জানায়। CI-তে ব্যবহার করুন, ডিফল্ট বিল্ড হিসেবে নয়।

## সাধারণ ভুল

| ভুল | যা হয় | সমাধান |
|---|---|---|
| `main` `go`-এর জন্য অপেক্ষা করবে ভাবা | goroutine চলার আগেই প্রসেস শেষ হতে পারে | `sync.WaitGroup` বা `spawn(...).wait()` ব্যবহার করুন |
| লক ছাড়া shared ডেটায় হাত দেওয়া | Data race: ফলাফল সময়ের উপর নির্ভর করে | `sync.Mutex`, বা `shared` + `lock`/`rlock` |
| Closure-এ অন্তর্নিহিতভাবে ভেরিয়েবল capture | কম্পাইল এরর: must be explicitly listed as inherited variable | লিখুন `fn [x] () {` |
| `mut` ভ্যালু receiver-এ `go c.inc()` | কম্পাইল এরর: non-reference mutable receiver | `&T` receiver ব্যবহার করুন বা মান পাঠান |
| `for x in ch` | কম্পাইল এরর: cannot index `chan T` | `for { x := <-ch or { break } }` |
| `chan<- int` / `<-chan int` | কম্পাইল এরর: channels are bidirectional | সাধারণ `chan T` ব্যবহার করুন |
| `or` ছাড়া বন্ধ channel-এ পাঠানো | রানটাইম প্যানিক: push on closed channel | `ch <- v or { ... }` |
| Capture করা `shared` ভেরিয়েবল লক করা | কম্পাইল এরর: the closure copy is not shared | `shared` প্যারামিটার হিসেবে পাঠান বা mutex ব্যবহার করুন |

## রেফারেন্স

| অপারেশন | অর্থ |
|---|---|
| `go f()` | `f` সমান্তরালে শুরু করে, ফলাফল ফেলে দেয় |
| `t := spawn f()` | `f` শুরু করে, হ্যান্ডেল রাখে |
| `t.wait()` | শেষ হওয়া পর্যন্ত ব্লক করে, ফলাফল ফেরত দেয় |
| `ch := chan T{}` | আনবাফার্ড channel |
| `ch := chan T{cap: n}` | `n` মানের জায়গাসহ বাফার্ড channel |
| `ch <- v` | পাঠানো (ভরা বা আনবাফার্ড হলে ব্লক করে) |
| `x := <-ch` | গ্রহণ (খালি হলে ব্লক করে) |
| `x := <-ch or { ... }` | গ্রহণ, বন্ধ channel-এর জন্য শাখাসহ |
| `ch <- v or { ... }` | পাঠানো, বন্ধ channel-এর জন্য শাখাসহ |
| `ch.close()` | আর পাঠানো নেই |
| `ch.closed` / `ch.len` | বন্ধ ফ্ল্যাগ / বাফার্ড মান |
| `ch.try_push(v)` / `ch.try_pop(mut x)` | নন-ব্লকিং, `.success` বা `.not_ready` দেয় |
| `select { ... }` | প্রথম প্রস্তুত channel অপারেশন জেতে |
| `lock x { ... }` / `rlock x { ... }` | `shared` ভেরিয়েবলে একচেটিয়া / ভাগ করা অ্যাক্সেস |

| `sync` আইটেম | ব্যবহার |
|---|---|
| `sync.WaitGroup` | কাজের দলের জন্য অপেক্ষা |
| `sync.Mutex` | একবারে একজন লেখক |
| `sync.RwMutex` | অনেক পাঠক বা একজন লেখক |
| `sync.Once` | ফাংশন ঠিক একবার চালায় |
| `sync.stdatomic` | Lock-free ইন্টিজার ও pointer অপারেশন |

## অনুশীলনী

1. তিনটি goroutine শুরু করুন যারা প্রত্যেকে নিজের id প্রিন্ট করে, `WaitGroup`
   দিয়ে যোগ করুন, তারপর `done` প্রিন্ট করুন।
2. একটি channel পাইপলাইন বানান: এক goroutine 1 থেকে 10 পাঠায়, দ্বিতীয়টি বর্গ
   করে, আর main goroutine ফলাফল যোগ করে।
3. `sync.Mutex` সহ একটি `Counter` লিখুন, ১০টি goroutine চালান যারা প্রত্যেকে
   এক হাজারবার ১ যোগ করে, আর চূড়ান্ত মান 10000 কি না দেখুন। তারপর লক সরিয়ে
   দেখুন ফলাফল এখনো 10000 হয় কি না।

## পরবর্তী

[অধ্যায় 15: C ইন্টরপ](ch15-c-interop.md)
