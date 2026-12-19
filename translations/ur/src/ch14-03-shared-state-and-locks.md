# Shared State and Locks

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

## مشترکہ متغیرات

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
