# Starting Tasks

ضع `go` أمام استدعاء دالة يعمل الاستدعاء متزامناً مع
بقية البرنامج:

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

`go` تعود فوراً. ترتيب الأسطر أعلاه غير ثابت، وقد
ينتهي البرنامج حتى قبل أن يطبع عامل أي شيء. هذا هو المقصود من
goroutine: إنها عمل مستقل، لا استدعاء دالة تستطيع الاعتماد عليه.

استدعاء `go` يتجاهل أي قيمة إرجاع. إذا احتجت النتيجة، استخدم `spawn`.

## ضم مهمة واحدة بـ `spawn`

`spawn` تبدأ الدالة أيضاً، لكنها تعيد مقبض خيط. استدعاء `wait()`
على المقبض يحجب حتى تنتهي الدالة ويعطيك قيمة إرجاعها:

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

`wait()` يمكن استدعاؤها مرة واحدة فقط لكل مقبض (ثانية تفشل وقت التشغيل)،
وهي ما يحوّل مهمة خلفية إلى مهمة مضمومة. الإغلاق يعمل
أيضاً:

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

## انتظار مجموعة بـ `sync.WaitGroup`

عندما يجب أن تنتهي عدة goroutines كلها قبل أن يكمل البرنامج، استخدم
`sync.WaitGroup`. أضف واحداً إلى العداد قبل بدء كل مهمة، وعلّمها منتهية
عند نهاية المهمة، وانتظر حتى يصل العداد إلى الصفر:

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

`defer` يضمن `done()` حتى لو عاد العامل مبكراً عبر
`return`. استدعاء `add` بعد بدء `wait` خطأ: قد يعود الانتظار
بينما المهمة الجديدة ما زالت تعمل.
