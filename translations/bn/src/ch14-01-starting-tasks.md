# Starting Tasks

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

## `spawn` দিয়ে একক কাজে যোগ দেওয়া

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

## `sync.WaitGroup` দিয়ে একটি দলের জন্য অপেক্ষা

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
