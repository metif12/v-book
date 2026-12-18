# فصل ۱۴: همزمانی

بیشتر برنامه‌ها وقتشان را در انتظار می‌گذرانند: برای یک دیسک، یک پاسخ شبکه، یا یک محاسبه طولانی. همزمانی به برنامه اجازه می‌دهد در طول آن انتظار کار دیگری انجام دهد. V سه ابزار برای آن می‌دهد:

- `go` یک تابع را در پس‌زمینه شروع می‌کند و فراموشش می‌کند.
- `spawn` یک تابع را در پس‌زمینه شروع می‌کند و دسته‌ای برمی‌گرداند که می‌توانید منتظرش بمانید.
- کانال‌ها و ماژول `sync` مقادیر را بین تکه‌های در حال اجرا جابه‌جا می‌کنند و از حافظه مشترکشان محافظت می‌کنند.

این فصل با شکل‌های ساده شروع می‌شود و با جزئیاتی تمام می‌شود که تعیین می‌کنند یک برنامه همزمان درست است یا فقط خوش‌شانس.

## مبانی

### شروع کار با `go`

`go` را جلوی فراخوانی یک تابع بگذارید تا آن فراخوانی همزمان با بقیه برنامه اجرا شود:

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

`go` فوراً برمی‌گردد. ترتیب خطوط بالا ثابت نیست و برنامه حتی ممکن است پیش از چاپ چیزی توسط یک worker تمام شود. همین نکته یک goroutine است: کار مستقل است، نه فراخوانی تابعی که بتوانید به آن تکیه کنید.

فراخوانی `go` هر مقدار بازگشتی را دور می‌ریزد. اگر نتیجه را لازم دارید، از `spawn` استفاده کنید.

### پیوستن به یک کار با `spawn`

`spawn` هم تابع را شروع می‌کند، اما دسته‌ای برای thread برمی‌گرداند. فراخوانی `wait()` روی دسته تا تمام شدن تابع مسدود می‌کند و مقدار بازگشتی‌اش را می‌دهد:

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

`wait()` فقط یک بار به ازای هر دسته قابل فراخوانی است (فراخوانی دوم در زمان اجرا شکست می‌خورد)، و همان چیزی است که یک کار پس‌زمینه را به کار پیوسته تبدیل می‌کند. یک بسته هم کار می‌کند:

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

### انتظار برای یک گروه با `sync.WaitGroup`

وقتی چند goroutine باید همه پیش از ادامه برنامه تمام شوند، از `sync.WaitGroup` استفاده کنید. پیش از شروع هر کار یکی به شمارنده اضافه کنید، وقتی کار تمام شد آن را انجام‌شده علامت بزنید، و منتظر رسیدن شمارنده به صفر بمانید:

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

`defer` تضمین می‌کند `done()` حتی اگر worker از طریق یک `return` زودتر برگردد اجرا شود. فراخوانی `add` پس از شروع `wait` یک باگ است: انتظار ممکن است برگردد در حالی که کار جدید هنوز در حال اجراست.

### کانال‌ها

کانال یک لوله نوع‌دار بین goroutine ها است. ارسال از `<-` در سمت چپ استفاده می‌کند، دریافت از آن در سمت راست:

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

`chan int{}` بدون بافر است: ارسال تا وقتی کسی دریافت نکند مسدود می‌شود. `chan int{cap: 2}` جا برای دو مقدار دارد، بنابراین ارسال‌های بالا مسدود نمی‌شوند. این روش کلاسیک تحویل کار به goroutine دیگر است:

```v
fn main() {
	ch := chan int{}
	go fn (ch chan int) {
		ch <- 42
	}(ch)
	println(<-ch)
}
```

goroutine اصلی روی `<-ch` مسدود می‌ماند تا فرستنده ۴۲ را در آن بگذارد.

### بستن یک کانال

`close()` می‌گوید دیگر مقداری ارسال نخواهد شد. دریافت از کانال بسته مقدار صفر عنصر را برمی‌گرداند، و شاخه `or` به شما می‌گوید کانال بسته شد به جای اینکه مقدار واقعی برسد:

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

همین الگوی `for` + `or { break }` روش تخلیه یک کانال در V است: شکل `for x in ch` وجود ندارد.

### ارسال و دریافت غیرمسدودکننده

`try_push` و `try_pop` هرگز مسدود نمی‌شوند. یک enum برمی‌گردانند: `.success` وقتی عملیات انجام شد، `.not_ready` وقتی کانال همین حالا نمی‌تواند مقداری را بپذیرد یا بدهد:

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

### محافظت از حالت مشترک

دو goroutine که بدون هماهنگی همان متغیر را بنویسند یک مسابقه داده تولید می‌کنند: نتیجه به زمان‌بندی بستگی دارد. `sync.Mutex` باعث می‌شود بخشی از کد که به مقدار دست می‌زند در هر زمان برای یک goroutine اجرا شود:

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

بخش قفل‌شده را کوتاه نگه دارید: هر چیزی داخلش، از جمله یک `println` کند، goroutine های دیگر را منتظر نگه می‌دارد.

وقتی خواندن زیاد اما نوشتن کم است، `sync.RwMutex` به خواننده‌ها اجازه می‌دهد همزمان اجرا شوند در حالی که نویسنده دسترسی انحصاری می‌گیرد:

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

`sync.Once` سومین عنصر ساده روزمره است: یک تابع را دقیقاً یک بار اجرا می‌کند، حتی وقتی چند goroutine صدایش بزنند:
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

`sync.arc` عنصر مالکیت مشترک است: یک `Arc[T]` یک مقدار هیپ را تا وقتی چند مالک کلون‌هایش را نگه داشته‌اند زنده نگه می‌دارد و وقتی آخرین‌شان رها شود آزادش می‌کند. شمارش به صورت اتمیک به‌روزرسانی می‌شود، پس کلون‌ها می‌توانند از مرزهای goroutine عبور کنند:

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

به حالت مالکیت نیاز دارد (`v -ownership run main.v`): وقتی مالکیت ردیابی شود، کامپایلر می‌داند هر دسته کجا از محدوده خارج می‌شود و آن را رها می‌کند. یک `Weak[T]` (`shared.downgrade()`، سپس `weak.upgrade()`) می‌تواند تخصیص را بدون زنده نگه داشتنش مشاهده کند. فصل ۱۸ خودِ حالت مالکیت را پوشش می‌دهد.

### متغیرهای مشترک

V یک نشانگر `shared` در سطح زبان هم دارد. متغیر مشترک فقط داخل بلوک‌های `lock` (نوشتن) یا `rlock` (خواندن) قابل دسترسی است و کامپایلر آن را اعمال می‌کند:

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

دسترسی به `total` بیرون یک بلوک lock خطای کامپایل است، نه سورپرایز زمان اجرا. همان نشانگر روی فیلدهای struct کار می‌کند:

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

### اتمیک‌ها

برای یک عدد صحیح یا اشاره‌گر، قفل سنگین‌تر از لازم است. `sync.stdatomic` عملیات اتمیک ارائه می‌دهد که بین goroutine ها امن‌اند:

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

`select` روی چند عملیات کانال به طور همزمان منتظر می‌ماند و شاخه‌ای را که اول آماده است اجرا می‌کند. شاخه timeout به صورت یک مدت نوشته می‌شود:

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

`select` می‌تواند ارسال هم بکند، و شاخه `else` وقتی هیچ چیزی آماده نیست اجرا می‌شود:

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

## عمیق‌تر

### بستن کانال واقعاً چه می‌کند

پس از `close()`، دریافت‌ها تا خالی شدن بافر با مقدار صفر ادامه می‌یابند و سپس فوراً مقدار صفر برمی‌گردانند. شاخه `or` روش تشخیص آن است:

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

ارسال روی کانال بسته panic زمان اجراست (`V panic: push on closed channel`). وقتی ممکن است فرستنده با بستن مسابقه کند، از شکل `or` ارسال استفاده کنید:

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

`ch.closed` یک ویژگی خواندنی است و `ch.len` تعداد مقادیر بافرشده را گزارش می‌دهد.

`close()` می‌تواند خطایی هم بگیرد. گیرنده‌ها آن را در شاخه `or` می‌بینند، که کانال را به راهی برای گزارش دلیل توقف یک تولیدکننده تبدیل می‌کند:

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

### قواعد کانال که دانستنشان ارزش دارد

کانال‌های V دوسویه‌اند. نوع کانال فقط-ارسال یا فقط-دریافت وجود ندارد، بنابراین این کامپایل نمی‌شود:

```v ignore
fn sender(ch chan<- int) {
	ch <- 42
}

fn receiver(ch <-chan int) {
	println(<-ch)
}
```

کانال قابل تکرار هم نیست. این خطای کامپایل است:

```v ignore
fn main() {
	ch := chan int{}
	for x in ch {
		println(x)
	}
}
```

به جای آن از `for { x := <-ch or { break } }` استفاده کنید. کانال‌ها می‌توانند struct و حتی مقدار تابع حمل کنند:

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

### بسته‌ها صریح می‌گیرند

یک بسته باید هر متغیر بیرونی که استفاده می‌کند را در براکت مربع فهرست کند. کامپایلر گرفتن ضمنی را رد می‌کند:

```v ignore
fn main() {
	msg := 'hello'
	f := fn () {
		println(msg) // error: `msg` must be explicitly listed as inherited variable
	}
	f()
}
```

اصلاح `fn [msg] () {` است. داخل یک حلقه، متغیر حلقه را بگیرید تا به ازای هر تکرار یک کپی داشته باشید:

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

گرفتن `i` در فهرست به هر بسته کپی خودش را می‌دهد، بنابراین سه تابع `0 1 2` چاپ می‌کنند.

### `go`، `spawn` و گیرنده‌های متد

`go` و `spawn` روی توابع و متدها کار می‌کنند، اما متدی با گیرنده مقدار `mut` را نمی‌توان این‌طور شروع کرد:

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

از گیرنده مرجع استفاده کنید (`fn (c &Counter) read()`) یا داده را صریح پاس دهید. فراخوانی `go` مقدار بازگشتی را هم بی‌صدا دور می‌ریزد؛ `spawn` شکلی است که آن را نگه می‌دارد:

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

### فرایند با `main` تمام می‌شود

وقتی `main` برمی‌گردد، فرایند خارج می‌شود، حتی اگر goroutine ها هنوز در حال اجرا باشند:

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

به همین دلیل `WaitGroup.wait()` یا `handle.wait()` مهم است: بدون پیوستن، کار پس‌زمینه ممکن است در میانه کارش کشته شود.

### استخر کارگر

کانال‌ها و یک WaitGroup در استخر کارگر استاندارد ترکیب می‌شوند: تولیدکنندگان کارها را می‌فرستند، کارگران مصرفشان می‌کنند، و بستن کانال کارها کارگران را پایان می‌دهد.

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

جمع همیشه ۵۵ است (`1 + 4 + 9 + 16 + 25`)، اما اینکه کدام کارگر کدام مربع را حساب می‌کند ثابت نیست.

### متغیرهای مشترک و بسته‌ها

متغیر `shared` را نمی‌توان در یک بسته گرفت و آنجا قفل کرد: گرفتن آن را کپی می‌کند و کپی دیگر مشترک نیست. کامپایلر می‌گوید `` `counter` must be declared as `shared` variable to be locked ``. داده مشترک را به تابعی با پارامتر `shared` پاس دهید، یا برای کار بین goroutine ها از structی با محافظ mutex استفاده کنید.

### ماژول `goroutines`

کتابخانه استاندارد ماژول `goroutines` را هم دارد که در README خود آزمایشی علامت خورده است. یک زمان‌بند GMP به سبک Go (goroutine هایی که روی thread های سیستم‌عامل مالتی‌پلکس می‌شوند) توصیف می‌کند، و `import goroutines` در کنار نحو معمول `go` کامپایل می‌شود. چون آزمایشی است، شکل‌های `go` و `spawn` این فصل چیزی است که باید به آن تکیه کنید.

### یافتن مسابقه‌ها

روی پلتفرم‌های پشتیبانی‌شده، با `-race` کامپایل کنید تا زیر ThreadSanitizer اجرا شود:

```bash
v -race run main.v
```

ساخت‌های مسابقه دسترسی‌های متناقض را با ردپای پشته گزارش می‌دهند. کندترند، حافظه بیشتری می‌خواهند و روی هر هدفی در دسترس نیستند - `v -race` روی ویندوز فهرست پلتفرم‌های پشتیبانی‌شده را گزارش می‌دهد. در CI استفاده‌شان کنید، نه به عنوان ساخت پیش‌فرض.

## اشتباهات رایج

| اشتباه | چه اتفاقی می‌افتد | اصلاح |
|---|---|---|
| انتظار اینکه `main` برای `go` صبر کند | فرایند ممکن است پیش از اجرای goroutine خارج شود | از `sync.WaitGroup` یا `spawn(...).wait()` استفاده کنید |
| دست زدن به داده مشترک بدون قفل | مسابقه داده: نتایج به زمان‌بندی بستگی دارند | `sync.Mutex`، یا `shared` + `lock`/`rlock` |
| گرفتن ضمنی متغیر در بسته | خطای کامپایل: must be explicitly listed as inherited variable | بنویسید `fn [x] () {` |
| `go c.inc()` روی گیرنده مقدار `mut` | خطای کامپایل: non-reference mutable receiver | از گیرنده `&T` استفاده کنید یا مقادیر را پاس دهید |
| `for x in ch` | خطای کامپایل: cannot index `chan T` | `for { x := <-ch or { break } }` |
| `chan<- int` / `<-chan int` | خطای کامپایل: channels are bidirectional | از `chan T` ساده استفاده کنید |
| ارسال روی کانال بسته بدون `or` | panic زمان اجرا: push on closed channel | `ch <- v or { ... }` |
| قفل کردن یک متغیر `shared` کپی‌شده | خطای کامپایل: the closure copy is not shared | آن را به عنوان پارامتر `shared` پاس دهید یا از mutex استفاده کنید |

## مرجع

| عملیات | معنی |
|---|---|
| `go f()` | شروع `f` به صورت همزمان، دور ریختن نتیجه‌اش |
| `t := spawn f()` | شروع `f`، نگه داشتن یک دسته |
| `t.wait()` | مسدود ماندن تا پایان، برگرداندن نتیجه |
| `ch := chan T{}` | کانال بدون بافر |
| `ch := chan T{cap: n}` | کانال بافردار با جا برای `n` مقدار |
| `ch <- v` | ارسال (وقتی پر یا بدون بافر است مسدود می‌شود) |
| `x := <-ch` | دریافت (وقتی خالی است مسدود می‌شود) |
| `x := <-ch or { ... }` | دریافت، با شاخه‌ای برای کانال بسته |
| `ch <- v or { ... }` | ارسال، با شاخه‌ای برای کانال بسته |
| `ch.close()` | دیگر ارسالی نیست |
| `ch.closed` / `ch.len` | پرچم بسته / مقادیر بافرشده |
| `ch.try_push(v)` / `ch.try_pop(mut x)` | غیرمسدودکننده، برگرداندن `.success` یا `.not_ready` |
| `select { ... }` | اولین عملیات کانال آماده برنده است |
| `lock x { ... }` / `rlock x { ... }` | دسترسی انحصاری / مشترک به متغیر `shared` |

| مورد `sync` | استفاده |
|---|---|
| `sync.WaitGroup` | انتظار برای گروهی از کارها |
| `sync.Mutex` | یک نویسنده در هر زمان |
| `sync.RwMutex` | خواننده‌های زیاد یا یک نویسنده |
| `sync.Once` | اجرای دقیقاً یک‌باره یک تابع |
| `sync.stdatomic` | عملیات بدون قفل روی عدد صحیح و اشاره‌گر |

## تمرین‌ها

1. سه goroutine شروع کنید که هر کدام شناسه‌شان را چاپ کند، با `WaitGroup` به آن‌ها بپیوندید و بعد `done` چاپ کنید.
2. یک خط لوله کانال بسازید: یک goroutine اعداد ۱ تا ۱۰ را می‌فرستد، دومی مربعشان می‌کند و goroutine اصلی نتایج را جمع می‌زند.
3. یک `Counter` با `sync.Mutex` بنویسید، ۱۰ goroutine اجرا کنید که هر کدام هزار بار ۱ اضافه می‌کنند، و بررسی کنید مقدار نهایی ۱۰۰۰۰ است. سپس قفل را بردارید و ببینید آیا نتیجه هنوز ۱۰۰۰۰ است.

## بعدی

[فصل ۱۵: فریم‌ورک وب Veb](ch15-veb-web-framework.md)
