# الفصل 14: التزامن

معظم البرامج تقضي وقتها في الانتظار: لقرص، أو إجابة شبكة، أو حساب طويل.
يتيح التزامن للبرنامج فعل شيء آخر خلال ذلك الانتظار.
تمنحك V ثلاث أدوات لذلك:

- `go` تبدأ دالة في الخلفية وتنساها.
- `spawn` تبدأ دالة في الخلفية وتعيد مقبضاً يمكنك الانتظار عليه.
- القنوات ووحدة `sync` تنقل القيم بين القطع العاملة وتحمي
  الذاكرة التي تتشاركها.

يبدأ هذا الفصل بالصيغ البسيطة وينتهي بالتفاصيل التي تحدد
ما إذا كان برنامج متزامن صحيحاً أم محظوظاً فقط.


## في هذا الفصل

- [بدء المهام](ch14-01-starting-tasks.md)
- [القنوات](ch14-02-channels.md)
- [الحالة المشتركة والأقفال](ch14-03-shared-state-and-locks.md)
- [العمليات الذرية و select](ch14-04-atomics-and-select.md)
- [التزامن المنظم](ch14-05-structured-concurrency.md)
- [التزامن](ch14-06-by-example-concurrency.md)

## التعمق أكثر

### ما يفعله إغلاق القناة فعلاً

بعد `close()`، تظل الاستقبالات تنجح بالقيمة الصفرية حتى يفرغ المخزن،
ثم تعيد القيمة الصفرية فوراً. فرع `or` هو كيف
تكشف ذلك:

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

الإرسال على قناة مغلقة توقف وقت التشغيل (`V panic: push on closed
channel`). عندما قد يتسابق مرسل مع مُغلِق، استخدم صيغة `or` للإرسال:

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

`ch.closed` خاصية مقروءة، و`ch.len` تبلّغ عن عدد القيم
المخزنة.

يمكن لـ `close()` أن تأخذ خطأً أيضاً. يراه المستقبلون في فرع `or`، وهذا
يحوّل القناة إلى وسيلة للإبلاغ عن سبب توقف المنتج:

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

### قواعد القنوات التي تستحق المعرفة

قنوات V ثنائية الاتجاه. لا توجد أنواع قنوات للإرسال فقط أو الاستقبال فقط،
لذا هذا لا يُصرَّف:

```v ignore
fn sender(ch chan<- int) {
	ch <- 42
}

fn receiver(ch <-chan int) {
	println(<-ch)
}
```

القناة أيضاً غير قابلة للتكرار. هذا خطأ تصريف:

```v ignore
fn main() {
	ch := chan int{}
	for x in ch {
		println(x)
	}
}
```

استخدم `for { x := <-ch or { break } }` بدلاً من ذلك. القنوات يمكن أن تحمل structs
وحتى قيم دوال:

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

### الإغلاقات تلتقط صراحةً

يجب أن يسرد الإغلاق كل متغير خارجي يستخدمه بين أقواس مربعة. ويرفض
المصرِّف الالتقاط الضمني:

```v ignore
fn main() {
	msg := 'hello'
	f := fn () {
		println(msg) // error: `msg` must be explicitly listed as inherited variable
	}
	f()
}
```

الإصلاح هو `fn [msg] () {`. داخل حلقة، التقط متغير الحلقة لتحصل على
نسخة واحدة لكل تكرار:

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

التقاط `i` في القائمة يعطي كل إغلاق نسخته، فتطبع الدوال الثلاث
`0 1 2`.

### `go` و `spawn` ومستقبلات الدوال

`go` و `spawn` تعملان على الدوال وعلى الدوال المرتبطة، لكن الدالة المرتبطة بمستقبل
قيمي `mut` لا يمكن تشغيلها بهذه الطريقة:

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

استخدم مستقبل مرجع (`fn (c &Counter) read()`) أو مرّر البيانات صراحةً.
واستدعاء `go` يتجاهل قيمة الإرجاع بصمت أيضاً؛ `spawn` هي الصيغة التي
تحفظها:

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

### العملية تنتهي مع `main`

عندما تعود `main`، تخرج العملية، حتى لو كانت goroutines ما زالت تعمل:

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

لهذا يهم `WaitGroup.wait()` أو `handle.wait()`: بدون ضم، قد تُقتل
مهمة خلفية في منتصف عملها.

### مجموعة العمال

القنوات مع WaitGroup تتحد في مجموعة العمال المعتادة: المنتجون يرسلون
المهام، والعمال يستهلكونها، وإغلاق قناة المهام ينهي العمال.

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

المجموع دائماً 55 (`1 + 4 + 9 + 16 + 25`)، لكن أي عامل يحسب أي
مربع غير ثابت.

### المتغيرات المشتركة والإغلاقات

متغير `shared` لا يمكن التقاطه في إغلاق وقفله هناك: الالتقاط
ينسخه، والنسخة لم تعد مشتركة. يقول المصرِّف
`` `counter` must be declared as `shared` variable to be locked ``. مرّر البيانات المشتركة
إلى دالة معلنة بمعامل `shared`، أو استخدم struct محمي بمُتكسِع (mutex)
للعمل عبر الـ goroutines.

### وحدة `goroutines`

المكتبة القياسية تتضمن أيضاً وحدة `goroutines`، معلّمة تجريبية في
README الخاص بها. تصف مجدول GMP بأسلوب Go (goroutines تتعدد على
خيوط نظام التشغيل)، و`import goroutines` يُصرَّف إلى جانب بناء `go`
العادي. ولأنها تجريبية، فأشكال `go` و `spawn` المعروضة في هذا
الفصل هي ما تعتمد عليه.

### اكتشاف السباقات

على المنصات المدعومة، صرّف بـ `-race` لتعمل تحت ThreadSanitizer:

```bash
v -race run main.v
```

بناءات السباق تبلّغ عن الوصولات المتعارضة مع تتبعات مكدس. إنها أبطأ وتستهلك
ذاكرة أكثر، وليست متاحة على كل هدف - فـ `v -race` على
Windows يطبع قائمة المنصات المدعومة. استخدمها في CI، لا كبنائك
الافتراضي.

## أخطاء شائعة

| الخطأ | ما يحدث | الإصلاح |
|---|---|---|
| توقع أن `main` تنتظر `go` | قد تخرج العملية قبل أن تعمل goroutine | استخدم `sync.WaitGroup` أو `spawn(...).wait()` |
| لمس بيانات مشتركة بلا قفل | سباق بيانات: النتائج تعتمد على التوقيت | `sync.Mutex`، أو `shared` + `lock`/`rlock` |
| التقاط متغير في إغلاق ضمنياً | خطأ تصريف: must be explicitly listed as inherited variable | اكتب `fn [x] () {` |
| `go c.inc()` على مستقبل قيمي `mut` | خطأ تصريف: non-reference mutable receiver | استخدم مستقبل `&T` أو مرّر القيم |
| `for x in ch` | خطأ تصريف: cannot index `chan T` | `for { x := <-ch or { break } }` |
| `chan<- int` / `<-chan int` | خطأ تصريف: channels are bidirectional | استخدم `chan T` العادي |
| الإرسال على قناة مغلقة بلا `or` | توقف وقت التشغيل: push on closed channel | `ch <- v or { ... }` |
| قفل متغير `shared` منسوخ | خطأ تصريف: the closure copy is not shared | مرّره كمعامل `shared` أو استخدم mutex |

## مرجع

| العملية | المعنى |
|---|---|
| `go f()` | ابدأ `f` متزامناً، وتجاهل نتيجتها |
| `t := spawn f()` | ابدأ `f`، واحتفظ بمقبض |
| `t.wait()` | احجب حتى الانتهاء، وأعد النتيجة |
| `ch := chan T{}` | قناة بلا مخزن |
| `ch := chan T{cap: n}` | قناة مخزنة تتسع لـ `n` قيمة |
| `ch <- v` | أرسل (يحجب عند الامتلاء أو بلا مخزن) |
| `x := <-ch` | استقبل (يحجب عند الفراغ) |
| `x := <-ch or { ... }` | استقبل، مع فرع لقناة مغلقة |
| `ch <- v or { ... }` | أرسل، مع فرع لقناة مغلقة |
| `ch.close()` | لا إرسال بعد الآن |
| `ch.closed` / `ch.len` | علامة الإغلاق / القيم المخزنة |
| `ch.try_push(v)` / `ch.try_pop(mut x)` | غير حاجز، يعيد `.success` أو `.not_ready` |
| `select { ... }` | أول عملية قناة جاهزة تفوز |
| `lock x { ... }` / `rlock x { ... }` | وصول حصري / مشترك إلى متغير `shared` |

| عنصر `sync` | الاستخدام |
|---|---|
| `sync.WaitGroup` | انتظار مجموعة مهام |
| `sync.Mutex` | كاتب واحد في كل مرة |
| `sync.RwMutex` | قرّاء كثيرون أو كاتب واحد |
| `sync.Once` | تشغيل دالة مرة واحدة بالضبط |
| `sync.stdatomic` | عمليات ذرية على الأعداد والمؤشرات |

## تمارين

1. ابدأ ثلاث goroutines تطبع كل واحدة معرّفها، اضممها بـ
   `WaitGroup`، ثم اطبع `done` بعدها.
2. ابنِ خط أنابيب قنوات: goroutine ترسل الأعداد من 1 إلى 10، وثانية
   تربّعها، وgoroutine الرئيسية تجمع النتائج.
3. اكتب `Counter` بـ `sync.Mutex`، شغّل 10 goroutines تضيف كل واحدة 1
   ألف مرة، وتحقق أن القيمة النهائية 10000. ثم أزل القفل
   وانظر هل تبقى النتيجة 10000.

## التالي

[الفصل 15: التفاعل مع C](ch15-c-interop.md)
