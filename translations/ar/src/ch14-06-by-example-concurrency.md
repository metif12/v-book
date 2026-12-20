# التزامن

الـ goroutines، والقنوات، والحالة المشتركة. [التزامن](ch14-concurrency.md) فيه
الشرح الكامل والمزالق.

## goroutine وقناة

القناة تزامن بين الاثنين، لذا تكون المخرجات حتمية:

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

## spawn وwait

`spawn` يحتفظ بقيمة الإرجاع؛ و`wait()` يجمعها:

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

## قناة بمخزن مؤقت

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

## الحالة المشتركة وlock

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

`lock` يأخذ قفل كتابة و`rlock` قفل قراءة؛ ويرفض المصرِّف لمس قيمة `shared`
خارج أحدهما.

## التالي

عُد إلى [الفصل 15: التفاعل مع C](ch15-c-interop.md)، أو تعمّق أكثر في
[الفصل 14: التزامن](ch14-concurrency.md).
