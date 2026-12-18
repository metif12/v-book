# কনকারেন্সি

গোরুটিন, চ্যানেল আর শেয়ার্ড স্টেট। সম্পূর্ণ ব্যাখ্যা আর ফাঁদগুলো আছে [কনকারেন্সি](ch14-concurrency.md)-তে।

## একটি গোরুটিন আর একটি চ্যানেল

চ্যানেল দুটিকে সিঙ্ক্রোনাইজ করে, তাই আউটপুট নির্ধারিত থাকে:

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

## spawn আর wait

`spawn` রিটার্ন মানটি ধরে রাখে; `wait()` সেটি সংগ্রহ করে:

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

## একটি বাফারড চ্যানেল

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

## শেয়ার্ড স্টেট আর lock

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

`lock` রাইট লক নেয় আর `rlock` রিড লক; এর বাইরে `shared` মান স্পর্শ করা কম্পাইলার প্রত্যাখ্যান করে।

## পরবর্তী

ফিরে যান [উদাহরণে V](by-example-01-hello-world.md)-তে, বা গভীরে যান [অধ্যায় 14: কনকারেন্সি](ch14-concurrency.md)-তে।
