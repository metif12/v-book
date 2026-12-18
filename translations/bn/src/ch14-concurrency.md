# অধ্যায় 14: কনকারেন্সি

বেশিরভাগ প্রোগ্রাম সময় কাটায় অপেক্ষায়: ডিস্ক, নেটওয়ার্কের উত্তর, বা দীর্ঘ
হিসাবের জন্য। কনকারেন্সি সেই অপেক্ষার সময় প্রোগ্রামকে অন্য কাজ করতে দেয়।
V এর জন্য তিনটি হাতিয়ার দেয়:

- `go` ব্যাকগ্রাউন্ডে একটি ফাংশন শুরু করে আর তাকে ভুলে যায়।
- `spawn` ব্যাকগ্রাউন্ডে একটি ফাংশন শুরু করে আর এমন হ্যান্ডেল দেয় যার জন্য অপেক্ষা করা যায়।
- Channel আর `sync` module চলমান টুকরোগুলোর মাঝে মান পাঠায় আর তারা যে মেমোরি ভাগ করে তা সুরক্ষিত রাখে।

এই অধ্যায় সহজ রূপ দিয়ে শুরু হয় আর শেষ হয় সেই খুঁটিনাটিতে যা ঠিক করে একটি কনকারেন্ট প্রোগ্রাম সঠিক নাকি শুধু ভাগ্যবান।

## মূল বিষয়

### `go` দিয়ে কাজ শুরু

ফাংশন কলের সামনে `go` বসান, তাহলে কলটি প্রোগ্রামের বাকি অংশের সাথে সমান্তরালে চলে:

```v
fn worker(id int) {
	println('worker ${id}')
}

fn main() {
	for i in 0 .. 3 {
		go worker(i)
	}
	println('main done')
}
```

`go` সাথে সাথে ফেরত আসে। উপরের লাইনগুলোর ক্রম নির্দিষ্ট নয়, আর কোনো worker কিছু প্রিন্ট করার আগেই প্রোগ্রাম শেষও হতে পারে। goroutine-এর মূল কথাই এটিই: এটি স্বাধীন কাজ, এমন ফাংশন কল নয় যার উপর নির্ভর করা যায়।

`go` কল যেকোনো রিটার্ন মান ফেলে দেয়। ফলাফল দরকার হলে `spawn` ব্যবহার করুন।

### `spawn` দিয়ে একক কাজে যোগ দেওয়া

`spawn`-ও ফাংশন শুরু করে, কিন্তু থ্রেড হ্যান্ডেল ফেরত দেয়। হ্যান্ডেলে `wait()` কল করলে ফাংশন শেষ হওয়া পর্যন্ত ব্লক হয় আর তার রিটার্ন মান দেয়:

```v
fn square(n int) int {
	return n * n
}

fn main() {
	t := spawn square(6)
	println(t.wait())
}
```
```output
36
```

`wait()` প্রতি হ্যান্ডেলে একবারই কল করা যায় (দ্বিতীয় কল রানটাইমে ব্যর্থ হয়), আর এটিই ব্যাকগ্রাউন্ড কাজকে জোড়া লাগানো কাজে বদলায়। Closure-ও কাজ করে:

```v
fn main() {
	t := spawn fn () int {
		return 6 * 7
	}()
	println(t.wait())
}
```
```output
42
```

### `sync.WaitGroup` দিয়ে একটি দলের জন্য অপেক্ষা

কয়েকটি goroutine সব শেষ হওয়ার পর প্রোগ্রাম চলবে এমন হলে `sync.WaitGroup` ব্যবহার করুন। প্রতিটি কাজ শুরুর আগে কাউন্টারে এক যোগ করুন, কাজ শেষে তা done চিহ্নিত করুন, আর কাউন্টার শূন্য হওয়ার জন্য অপেক্ষা করুন:

```v
import sync

fn worker(id int, mut wg sync.WaitGroup) {
	defer {
		wg.done()
	}
	println('worker ${id} done')
}

fn main() {
	mut wg := sync.new_waitgroup()
	for i in 0 .. 3 {
		wg.add(1)
		go worker(i, mut wg)
	}
	wg.wait()
	println('all workers finished')
}
```

`defer` `return` দিয়ে আগেভাগে ফিরলেও `done()` নিশ্চিত করে। `wait` শুরু হওয়ার পর `add` কল করা বাগ: নতুন কাজ এখনো চলা অবস্থাতেও wait ফিরে আসতে পারে।

### Channel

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

### Channel বন্ধ করা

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

### নন-ব্লকিং পাঠানো আর গ্রহণ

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

### ভাগ করা অবস্থা সুরক্ষা

দুই goroutine সমন্বয় ছাড়া একই ভেরিয়েবলে লিখলে data race হয়: ফলাফল সময়ের উপর নির্ভর করে। `sync.Mutex` মানটিতে হাত দেওয়া কোডের অংশ একবারে এক goroutine-এর জন্য চালায়:

```v
import sync

struct Counter {
mut:
	mu    &sync.Mutex
	count int
}

fn (mut c Counter) add(n int) {
	c.mu.lock()
	c.count += n
	c.mu.unlock()
}

fn (c Counter) get() int {
	c.mu.lock()
	defer {
		c.mu.unlock()
	}
	return c.count
}

fn main() {
	mut c := &Counter{
		mu:    sync.new_mutex()
		count: 0
	}
	c.add(5)
	c.add(3)
	println(c.get())
}
```
```output
8
```

লক করা অংশ ছোট রাখুন: এর ভিতরের সবকিছু, ধীর `println`-ও, অন্য goroutine-কে অপেক্ষা করায়।

অনেকে পড়ে আর কম লোকে লেখে এমন সময় `sync.RwMutex` পাঠকদের একসাথে চলতে দেয় আর লেখককে একচেটিয়া অ্যাক্সেস দেয়:

```v
import sync

struct Cache {
mut:
	mu   &sync.RwMutex
	data map[string]int
}

fn (mut c Cache) set(key string, value int) {
	c.mu.lock()
	c.data[key] = value
	c.mu.unlock()
}

fn (c Cache) get(key string) int {
	c.mu.rlock()
	defer {
		c.mu.runlock()
	}
	return c.data[key]
}

fn main() {
	mut c := &Cache{
		mu:   sync.new_rwmutex()
		data: map[string]int{}
	}
	c.set('a', 1)
	c.set('b', 2)
	println(c.get('a'))
	println(c.get('b'))
}
```
```output
1
2
```

`sync.Once` তৃতীয় দৈনন্দিন primitive: ফাংশন ঠিক একবার চালায়, এমনকি কয়েকটি goroutine কল করলেও:

```v
import sync

fn main() {
	mut once := sync.new_once()
	once.do(fn () {
		println('runs once')
	})
	once.do(fn () {
		println('never printed')
	})
}
```
```output
runs once
```

`sync.arc` হল শেয়ারড-ওনারশিপ primitive: একটি `Arc[T]` একটি হিপ মান বাঁচিয়ে রাখে যখন কয়েকজন মালিক তার clone ধরে রাখে, আর শেষ মালিকটি চলে গেলে তা মুক্ত করে। কাউন্টারটি atomically আপডেট হয়, তাই clone-গুলো goroutine সীমানা পেরোতে পারে:

```v ignore
import sync.arc

struct Config {
	name string
}

fn main() {
	shared := arc.new(Config{ name: 'server' })
	copy := shared.clone()
	println(copy.get().name)       // both handles see the same value
	println(shared.strong_count()) // 2
}
```

এর জন্য ownership মোড দরকার (`v -ownership run main.v`): ownership ট্র্যাক থাকলে কম্পাইলার জানে প্রতিটি handle কখন স্কোপ ছাড়ে আর তা ছেড়ে দেয়। একটি `Weak[T]` (`shared.downgrade()`, তারপর `weak.upgrade()`) অ্যালোকেশনটি সচল না রেখেও তা পর্যবেক্ষণ করতে পারে। অধ্যায় 18 নিজেই ownership মোড কভার করে।

### Shared ভেরিয়েবল

V-তে ভাষা-স্তরের `shared` চিহ্নও আছে। shared ভেরিয়েবলে শুধু `lock` (লেখা) বা `rlock` (পড়া) ব্লকের ভিতরে হাত দেওয়া যায়, আর কম্পাইলার তা প্রয়োগ করে:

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

লক ব্লকের বাইরে `total`-এ হাত দেওয়া রানটাইমের চমক নয়, কম্পাইল এরর। একই চিহ্ন struct ফিল্ডেও কাজ করে:

```v
struct Account {
mut:
	balance shared i64
}

fn (mut a Account) deposit(n i64) {
	lock a.balance {
		a.balance += n
	}
}

fn (a Account) total() i64 {
	rlock a.balance {
		return a.balance
	}
}

fn main() {
	mut a := Account{}
	a.deposit(10)
	a.deposit(5)
	println(a.total())
}
```
```output
15
```

### Atomic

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

### `select`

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

[অধ্যায় 15: Veb ওয়েব ফ্রেমওয়ার্ক](ch15-veb-web-framework.md)
