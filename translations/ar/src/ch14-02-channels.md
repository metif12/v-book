# Channels

القناة أنبوب مكتوب النوع بين goroutines. الإرسال يستخدم `<-` على اليسار،
والاستقبال يستخدمها على اليمين:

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

`chan int{}` بلا مخزن: الإرسال يحجب حتى يستقبل أحد. `chan int{cap: 2}`
لها مكان لقيمتين، فلا تحجب الإرسالات أعلاه. هذه هي الطريقة الكلاسيكية
لتسليم عمل إلى goroutine أخرى:

```v
fn main() {
	ch := chan int{}
	go fn (ch chan int) {
		ch <- 42
	}(ch)
	println(<-ch)
}
```

تحجب goroutine الرئيسية على `<-ch` حتى يضع المرسل 42.

## إغلاق قناة

`close()` تقول أنه لن تُرسل قيم أكثر. الاستقبال من قناة مغلقة
يعيد القيمة الصفرية للعنصر، وفرع `or` يخبرك أن القناة
أُغلقت بدلاً من وصول قيمة حقيقية:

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

نمط `for` + `or { break }` هذا هو طريقة استنزاف قناة في V: لا يوجد
شكل `for x in ch`.

## إرسال واستقبال غير حاجزين

`try_push` و `try_pop` لا يحجبان أبداً. يعيدان enum: `.success` عندما
تحدث العملية، و`.not_ready` عندما لا تستطيع القناة قبول أو تقديم
قيمة في الوقت الحالي:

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
