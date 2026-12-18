# باب ۱۴: ہم آہنگی

زیادہ تر پروگرام اپنا وقت انتظار میں گزارتے ہیں: ڈسک، نیٹ ورک کے جواب، یا کسی طویل حساب کے لیے۔
ہم آہنگی پروگرام کو اس انتظار کے دوران کچھ اور کرنے دیتی ہے۔
V اس کے لیے تین اوزار دیتا ہے:

- `go` کسی فنکشن کو پس منظر میں شروع کر کے اسے بھول جاتا ہے۔
- `spawn` کسی فنکشن کو پس منظر میں شروع کرتا ہے اور ایسا ہینڈل واپس دیتا ہے جس کا انتظار آپ کر سکیں۔
- چینلز اور `sync` ماڈیول چلتی ہوئی اکائیوں کے درمیان قدریں منتقل کرتے ہیں اور
  ان کی مشترکہ میموری کی حفاظت کرتے ہیں۔

یہ باب سادہ شکلوں سے شروع ہو کر ان تفصیلات پر ختم ہوتا ہے جو طے کرتی ہیں کہ ہم آہنگ پروگرام
درست ہے یا صرف خوش قسمت۔

## بنیادی باتیں

### `go` سے کام شروع کرنا

کسی فنکشن کال سے پہلے `go` لگا دیں اور کال پروگرام کے باقی حصے کے ساتھ ساتھ چلے گی:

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

`go` فوراً واپس آ جاتا ہے۔ اوپر والی لائنوں کی ترتیب مقرر نہیں، اور پروگرام
کسی ورکر کے کچھ پرنٹ کرنے سے بھی پہلے ختم ہو سکتا ہے۔ یہی گورٹین کا مقصد ہے:
یہ آزاد کام ہے، کوئی ایسا فنکشن کال نہیں جس پر آپ بھروسہ کر سکیں۔

`go` کال کوئی واپسی قدر نظر انداز کر دیتی ہے۔ نتیجہ چاہیے تو `spawn` استعمال کریں۔

### `spawn` سے ایک کام جوڑنا

`spawn` بھی فنکشن شروع کرتا ہے، لیکن تھریڈ ہینڈل واپس دیتا ہے۔ ہینڈل پر `wait()`
بلانا فنکشن کے مکمل ہونے تک روکتا ہے اور اس کی واپسی قدر دیتا ہے:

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

`wait()` فی ہینڈل صرف ایک بار بلایا جا سکتا ہے (دوسری کال رن ٹائم پر ناکام ہوتی ہے)،
اور یہی پس منظر کے کام کو جڑے ہوئے کام میں بدلتا ہے۔ کلوزر بھی چلتا ہے:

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

### `sync.WaitGroup` سے گروہ کا انتظار

جب کئی گورٹینز کو پروگرام کے جاری ہونے سے پہلے مکمل ہونا ہو، `sync.WaitGroup` استعمال کریں۔
ہر کام شروع کرنے سے پہلے کاؤنٹر میں ایک شامل کریں، کام کے خاتمے پر اسے مکمل نشان زد کریں،
اور کاؤنٹر کے صفر ہونے کا انتظار کریں:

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

`defer` `done()` کی ضمانت دیتا ہے، چاہے ورکر `return` سے جلدی واپس آ جائے۔
`wait` شروع ہونے کے بعد `add` بلانا بگ ہے: انتظار واپس آ سکتا ہے جبکہ نیا کام اب بھی چل رہا ہو۔

### چینلز

چینل گورٹینز کے درمیان ایک ٹائپ شدہ پائپ ہے۔ بھیجنے میں `<-` بائیں،
وصول کرنے میں دائیں استعمال ہوتا ہے:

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

`chan int{}` بغیر بفر ہے: بھیجنا تب تک روکتا ہے جب تک کوئی وصول نہ کرے۔ `chan int{cap: 2}`
میں دو قدروں کی جگہ ہے، اس لیے اوپر والے بھیجنے نہیں روکتے۔ یہ کام دوسری گورٹین کو دینے کا کلاسیک طریقہ ہے:

```v
fn main() {
	ch := chan int{}
	go fn (ch chan int) {
		ch <- 42
	}(ch)
	println(<-ch)
}
```

مرکزی گورٹین `<-ch` پر تب تک رکتی ہے جب تک بھیجنے والا 42 اندر نہ رکھے۔

### چینل بند کرنا

`close()` کہتا ہے کہ مزید قدریں نہیں بھیجی جائیں گی۔ بند چینل سے وصولی عنصر کی صفر قدر
واپس کرتی ہے، اور `or` شاخ بتاتی ہے کہ حقیقی قدر آنے کے بجائے چینل بند ہوا:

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

یہ `for` + `or { break }` پیٹرن V میں چینل خالی کرنے کا طریقہ ہے: کوئی
`for x in ch` شکل نہیں ہے۔

### بغیر رکاوٹ بھیجنا اور وصول کرنا

`try_push` اور `try_pop` کبھی نہیں روکتے۔ وہ ایک enum واپس کرتے ہیں: `.success` جب
عمل ہو گیا، `.not_ready` جب چینل ابھی قدر قبول یا مہیا نہ کر سکا:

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

### مشترکہ حالت کی حفاظت

دو گورٹینز جو بغیر ہم آہنگی کے ایک ہی متغیر میں لکھیں، ڈیٹا ریس پیدا کرتی ہیں: نتیجہ وقت پر منحصر ہوتا ہے۔
`sync.Mutex` اس کوڈ کے حصے کو جس میں قدر چھوئی جاتی ہے، ایک وقت میں ایک گورٹین کے لیے چلاتا ہے:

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

لاک والا حصہ مختصر رکھیں: اس کے اندر ہر چیز، بشمول سست
`println`، دوسری گورٹینز کو انتظار کراتی ہے۔

جب بہت سے گورٹینز پڑھیں اور تھوڑے لکھیں، `sync.RwMutex` پڑھنے والوں کو ایک ساتھ چلنے دیتا ہے
جبکہ لکھنے والے کو خصوصی رسائی ملتی ہے:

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

`sync.Once` تیسرا روزمرہ primitive ہے: یہ فنکشن کو بالکل ایک بار چلاتا ہے،
چاہے کئی گورٹینز اسے بلائیں:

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

`sync.arc` مشترکہ ملکیت کا primitive ہے: ایک `Arc[T]` ایک ہیپ قدر کو زندہ رکھتا ہے جبکہ کئی مالک اس کے کلونز رکھتے ہیں، اور جب آخری والا ڈراپ ہو تو اسے آزاد کر دیتا ہے۔ گنتی ایٹومک طور پر اپ ڈیٹ ہوتی ہے، اس لیے کلونز گورٹین کی حدود پار کر سکتے ہیں:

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

اس کے لیے ملکیت موڈ درکار ہے (`v -ownership run main.v`): ملکیت ٹریک ہونے پر کمپائلر جانتا ہے کہ ہر ہینڈل کب اسکوپ سے نکلتا ہے اور اسے ڈراپ کرتا ہے۔ ایک `Weak[T]` (`shared.downgrade()`، پھر `weak.upgrade()`) ایلوکیشن کو زندہ رکھے بغیر اس کا مشاہدہ کر سکتا ہے۔ باب ۱۸ خود ملکیت موڈ ڈھانپتا ہے۔

### مشترکہ متغیرات

V میں زبان کی سطح پر `shared` نشان بھی ہے۔ مشترکہ متغیر صرف
`lock` (لکھنا) یا `rlock` (پڑھنا) بلاکس کے اندر چھویا جا سکتا ہے، اور کمپائلر یہ نافذ کرتا ہے:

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

لاک بلاک کے باہر `total` تک رسائی کمپائل خرابی ہے، رن ٹائم کا حیران کن نتیجہ نہیں۔ یہی نشان
struct فیلڈز پر بھی چلتا ہے:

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

### ایٹومکس

ایک انٹیجر یا پوائنٹر کے لیے لاک ضرورت سے بھاری ہے۔ `sync.stdatomic`
ایٹومک عمل مہیا کرتا ہے جو گورٹینز کے درمیان محفوظ ہیں:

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

`select` ایک ساتھ کئی چینل عملوں کا انتظار کرتا ہے اور وہ شاخ چلاتا ہے جو
پہلے تیار ہو۔ ٹائم آؤٹ شاخ دورانیے کے طور پر لکھی جاتی ہے:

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

`select` بھیج بھی سکتا ہے، اور جب کچھ تیار نہ ہو تو `else` شاخ چلتی ہے:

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

## گہرا جائزہ

### چینل بند کرنا اصل میں کیا کرتا ہے

`close()` کے بعد، وصولیاں صفر قدر کے ساتھ کامیاب ہوتی رہتی ہیں جب تک بفر
خالی نہ ہو، پھر فوراً صفر قدر واپس کرتی ہیں۔ اسی کو پہچاننے کا ذریعہ `or` شاخ ہے:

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

بند چینل پر بھیجنا رن ٹائم پینک ہے (`V panic: push on closed
channel`)۔ جب بھیجنے والا بند کرنے والے سے مقابلہ کر سکے، بھیجنے کی `or` شکل استعمال کریں:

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

`ch.closed` پڑھنے کے قابل خاصیت ہے، اور `ch.len` بتاتا ہے کہ کتنی قدریں بفر میں ہیں۔

`close()` خرابی بھی لے سکتا ہے۔ وصول کرنے والے اسے `or` شاخ میں دیکھتے ہیں، جو
چینل کو اس بات کے بتانے کا ذریعہ بنا دیتا ہے کہ پروڈیوسر کیوں رکا:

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

### چینل کے قابلِ ذکر قواعد

V کے چینلز دو طرفہ ہیں۔ صرف بھیجنے والے یا صرف وصول کرنے والے چینل
ٹائپس نہیں، اس لیے یہ کمپائل نہیں ہوتا:

```v ignore
fn sender(ch chan<- int) {
	ch <- 42
}

fn receiver(ch <-chan int) {
	println(<-ch)
}
```

چینل قابلِ تکرار بھی نہیں۔ یہ کمپائل خرابی ہے:

```v ignore
fn main() {
	ch := chan int{}
	for x in ch {
		println(x)
	}
}
```

اس کے بجائے `for { x := <-ch or { break } }` استعمال کریں۔ چینلز structs اور
یہاں تک کہ فنکشن قدریں لے جا سکتے ہیں:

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

### کلوزرز صریح کیپچر کرتے ہیں

کلوزر کو ہر بیرونی متغیر مربع بریکٹس میں درج کرنا ہوتا ہے جو وہ استعمال کرتا ہے۔
کمپائلر خفیہ کیپچر رد کر دیتا ہے:

```v ignore
fn main() {
	msg := 'hello'
	f := fn () {
		println(msg) // error: `msg` must be explicitly listed as inherited variable
	}
	f()
}
```

حل ہے `fn [msg] () {`۔ لوپ کے اندر، لوپ متغیر پکڑیں تاکہ ہر تکرار کے لیے ایک
کاپی ملے:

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

فہرست میں `i` پکڑنے سے ہر کلوزر کو اپنی کاپی ملتی ہے، اس لیے تینوں
فنکشن `0 1 2` پرنٹ کرتے ہیں۔

### `go`، `spawn` اور میتھڈ ریسیورز

`go` اور `spawn` فنکشنز اور میتھڈز پر چلتے ہیں، لیکن `mut`
ویلیو ریسیور والا میتھڈ اس طرح شروع نہیں کیا جا سکتا:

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

حوالہ ریسیور (`fn (c &Counter) read()`) استعمال کریں یا ڈیٹا صریحاً دیں۔
`go` کال واپسی قدر بھی خاموشی سے نظر انداز کر دیتی ہے؛ `spawn` وہ شکل ہے جو اسے رکھتی ہے:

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

### پروسیس `main` کے ساتھ ختم ہوتا ہے

جب `main` واپس آتا ہے، پروسیس ختم ہو جاتا ہے، چاہے گورٹینز اب بھی چل رہی ہوں:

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

اسی لیے `WaitGroup.wait()` یا `handle.wait()` اہم ہے: جوڑ کے بغیر، پس منظر کا کام اپنے کام کے بیچ میں ہی مارا جا سکتا ہے۔

### ورکر پول

چینلز اور WaitGroup مل کر معیاری ورکر پول بناتے ہیں: پروڈیوسرز جابز بھیجتے ہیں، ورکرز انہیں کھاتے ہیں، اور جاب چینل بند کرنا ورکرز کو ختم کرتا ہے۔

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

میزان ہمیشہ 55 ہے (`1 + 4 + 9 + 16 + 25`)، لیکن کون سا ورکر کون سا
مربع نکالتا ہے، یہ مقرر نہیں۔

### مشترکہ متغیرات اور کلوزرز

`shared` متغیر کو کلوزر میں پکڑ کر وہاں لاک نہیں کیا جا سکتا: کیپچر اسے کاپی کر
دیتا ہے، اور کاپی مزید مشترکہ نہیں رہتی۔ کمپائلر کہتا ہے
`` `counter` must be declared as `shared` variable to be locked ``۔ مشترکہ
ڈیٹا ایسے فنکشن کو دیں جو `shared` پیرامیٹر کے ساتھ اعلان ہو، یا گورٹینز کے درمیان کام کے لیے میوٹیکس سے محفوظ struct استعمال کریں۔

### `goroutines` ماڈیول

معیاری لائبریری میں `goroutines` ماڈیول بھی آتا ہے، جو اپنے README میں تجرباتی قرار دیا گیا ہے۔
یہ Go انداز کا GMP شیڈولر بیان کرتا ہے (گورٹینز جو OS تھریڈز پر ملٹی پلیکس ہوتی ہیں)، اور `import goroutines` عام `go`
نحو کے ساتھ کمپائل ہوتا ہے۔ چونکہ یہ تجرباتی ہے، اس باب میں دکھائی گئی `go` اور `spawn` شکلیں ہی وہ ہیں جن پر انحصار کرنا چاہیے۔

### ریسز ڈھونڈنا

معاونت یافتہ پلیٹ فارمز پر `-race` کے ساتھ کمپائل کریں تاکہ ThreadSanitizer کے تحت چلے:

```bash
v -race run main.v
```

ریس بلڈز متصادم رسائیوں کو اسٹیک ٹریس کے ساتھ رپورٹ کرتے ہیں۔ وہ سست ہوتے ہیں اور
زیادہ میموری لیتے ہیں، اور ہر ہدف پر دستیاب نہیں ہوتے - ونڈوز پر `v -race`
معاونت یافتہ پلیٹ فارمز کی فہرست بتاتا ہے۔ انہیں CI میں استعمال کریں، اپنے ڈیفالٹ بلڈ کے طور پر نہیں۔

## عام غلطیاں

| غلطی | کیا ہوتا ہے | حل |
|---|---|---|
| یہ توقع کہ `main`، `go` کا انتظار کرے گا | پروسیس گورٹین چلنے سے پہلے ختم ہو سکتا ہے | `sync.WaitGroup` یا `spawn(...).wait()` استعمال کریں |
| لاک کے بغیر مشترکہ ڈیٹا چھونا | ڈیٹا ریس: نتائج وقت پر منحصر ہوتے ہیں | `sync.Mutex`، یا `shared` + `lock`/`rlock` |
| کلوزر میں متغیر خفیہ طور پر پکڑنا | کمپائل خرابی: must be explicitly listed as inherited variable | `fn [x] () {` لکھیں |
| `mut` ویلیو ریسیور پر `go c.inc()` | کمپائل خرابی: non-reference mutable receiver | `&T` ریسیور استعمال کریں یا قدریں دیں |
| `for x in ch` | کمپائل خرابی: cannot index `chan T` | `for { x := <-ch or { break } }` |
| `chan<- int` / `<-chan int` | کمپائل خرابی: چینلز دو طرفہ ہیں | سادہ `chan T` استعمال کریں |
| بغیر `or` بند چینل پر بھیجنا | رن ٹائم پینک: push on closed channel | `ch <- v or { ... }` |
| کاپی شدہ `shared` متغیر کو لاک کرنا | کمپائل خرابی: the closure copy is not shared | اسے `shared` پیرامیٹر کے طور پر دیں یا میوٹیکس استعمال کریں |

## حوالہ

| عمل | مطلب |
|---|---|
| `go f()` | `f` ہم آہنگی سے شروع کریں، اس کا نتیجہ چھوڑ دیں |
| `t := spawn f()` | `f` شروع کریں، ہینڈل رکھیں |
| `t.wait()` | مکمل ہونے تک روکیں، نتیجہ واپس کریں |
| `ch := chan T{}` | بغیر بفر چینل |
| `ch := chan T{cap: n}` | `n` قدروں کی جگہ والا بفر چینل |
| `ch <- v` | بھیجیں (بھرے یا بغیر بفر پر روکتا ہے) |
| `x := <-ch` | وصول کریں (خالی ہونے پر روکتا ہے) |
| `x := <-ch or { ... }` | وصول کریں، بند چینل کے لیے شاخ کے ساتھ |
| `ch <- v or { ... }` | بھیجیں، بند چینل کے لیے شاخ کے ساتھ |
| `ch.close()` | مزید بھیجنے نہیں |
| `ch.closed` / `ch.len` | بند کی علامت / بفر میں قدریں |
| `ch.try_push(v)` / `ch.try_pop(mut x)` | بغیر رکاوٹ، `.success` یا `.not_ready` واپس کرتا ہے |
| `select { ... }` | پہلا تیار چینل عمل جیتتا ہے |
| `lock x { ... }` / `rlock x { ... }` | `shared` متغیر تک خصوصی / مشترکہ رسائی |

| `sync` آئٹم | استعمال |
|---|---|
| `sync.WaitGroup` | کاموں کے گروہ کا انتظار |
| `sync.Mutex` | ایک وقت میں ایک لکھنے والا |
| `sync.RwMutex` | کئی پڑھنے والے یا ایک لکھنے والا |
| `sync.Once` | فنکشن بالکل ایک بار چلائیں |
| `sync.stdatomic` | بغیر لاک انٹیجر اور پوائنٹر عمل |

## مشقیں

1. تین گورٹینز شروع کریں جو ہر ایک اپنا id پرنٹ کرے، انہیں
   `WaitGroup` سے جوڑیں، اور بعد میں `done` پرنٹ کریں۔
2. چینل پائپ لائن بنائیں: ایک گورٹین 1 سے 10 تک اعداد بھیجے، دوسرا
   ان کے مربع نکالے، اور مرکزی گورٹین نتائج جمع کرے۔
3. `sync.Mutex` والا `Counter` لکھیں، 10 گورٹینز چلائیں جو ہر ایک ہزار بار 1
   شامل کرے، اور جانچیں کہ آخری قدر 10000 ہے۔ پھر لاک ہٹا کر دیکھیں کہ نتیجہ اب بھی 10000 آتا ہے یا نہیں۔

## اگلا

[باب ۱۵: Veb ویب فریم ورک](ch15-veb-web-framework.md)
