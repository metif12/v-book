# Shared State and Locks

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

## Shared ভেরিয়েবল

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
