# ہم آہنگی

گوروٹینز، چینلز اور مشترکہ حالت۔ [ہم آہنگی](ch14-concurrency.md) میں
پوری وضاحت اور پھندے موجود ہیں۔

## گوروٹین اور چینل

چینل دونوں کو ہم وقت کرتا ہے، اس لیے آؤٹ پٹ مقرر رہتا ہے:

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

## spawn اور wait

`spawn` واپسی کی قدر سنبھال رکھتا ہے؛ `wait()` اسے جمع کرتا ہے:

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

## بفر والا چینل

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

## مشترکہ حالت اور lock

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

`lock` رائٹ لاک لیتا ہے اور `rlock` ریڈ لاک؛ کمپائلر کسی `shared` قدر کو ان کے باہر
چھونے کو مسترد کرتا ہے۔

## اگلا

[مثالوں کے ذریعے V](by-example-01-hello-world.md) پر واپس، یا
[باب ۱۴: ہم آہنگی](ch14-concurrency.md) میں مزید گہرائی۔
