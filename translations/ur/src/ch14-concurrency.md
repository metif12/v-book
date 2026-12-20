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


## اس باب میں

- [کام شروع کرنا](ch14-01-starting-tasks.md)
- [چینلز](ch14-02-channels.md)
- [مشترکہ حالت اور لاک](ch14-03-shared-state-and-locks.md)
- [اٹامکس اور select](ch14-04-atomics-and-select.md)
- [اسٹرکچرڈ کنکرنسی](ch14-05-structured-concurrency.md)
- [ہم آہنگی](ch14-06-by-example-concurrency.md)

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

[باب ۱۵: C انٹراپ](ch15-c-interop.md)
