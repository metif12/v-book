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

## الأساسيات

### بدء العمل بـ `go`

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

### ضم مهمة واحدة بـ `spawn`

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

### انتظار مجموعة بـ `sync.WaitGroup`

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

### القنوات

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

### إغلاق قناة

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

### إرسال واستقبال غير حاجزين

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

### حماية الحالة المشتركة

اثنتان من goroutines تكتبان المتغير نفسه دون تنسيق تنتجان سباق
بيانات: النتيجة تعتمد على التوقيت. `sync.Mutex` يجعل القسم من الكود
الذي يلمس القيمة يعمل لـ goroutine واحدة في كل مرة:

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

أبقِ القسم المقفول قصيراً: كل شيء داخله، بما فيه `println` بطيء، يجعل
goroutines أخرى تنتظر.

عندما يقرأ كثيرون ويكتب قليلون، `sync.RwMutex` يتيح للقرّاء العمل في
الوقت نفسه بينما يحصل الكاتب على وصول حصري:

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

`sync.Once` هو البدائي الثالث اليومي: يشغّل دالة مرة واحدة بالضبط،
حتى عندما تستدعيها عدة goroutines:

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

`sync.arc` هو بدائي الملكية المشتركة: يبقي `Arc[T]` قيمة واحدة في الكومة حية بينما تحمل عدة مالكين نسخاً منها، ويحرّرها عندما يُسقَط آخر مالك. يُحدَّث العداد ذرياً، لذا يمكن للنسخ عبور حدود goroutines:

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

يتطلب ذلك وضع الملكية (`v -ownership run main.v`): مع تتبع الملكية، يعرف المصرِّف متى يخرج كل مقبض من النطاق فيُسقطه. و`Weak[T]` (`shared.downgrade()`، ثم `weak.upgrade()`) يمكنه مراقبة التخصيص دون إبقائه حياً. يغطي الفصل 18 وضع الملكية نفسه.

### المتغيرات المشتركة

لدى V أيضاً علامة `shared` على مستوى اللغة. المتغير المشترك لا يمكن
لمسه إلا داخل بلوكات `lock` (كتابة) أو `rlock` (قراءة)، والمصرِّف يفرض
ذلك:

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

الوصول إلى `total` خارج بلوك قفل خطأ تصريف، لا مفاجأة وقت تشغيل. العلامة نفسها تعمل على حقول الـ struct:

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

### الذريات (Atomics)

لعدد صحيح أو مؤشر واحد، القفل أثقل من اللازم. `sync.stdatomic`
يوفر عمليات ذرية آمنة عبر goroutines:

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

`select` ينتظر على عدة عمليات قناة في وقت واحد ويشغّل الفرع الجاهز
أولاً. فرع المهلة يُكتب كمدة زمنية:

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

`select` يمكنه الإرسال أيضاً، وفرع `else` يعمل عندما لا شيء جاهز:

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

[الفصل 15: إطار عمل Veb للويب](ch15-veb-web-framework.md)
