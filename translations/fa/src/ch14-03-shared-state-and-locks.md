# وضعیت مشترک و lockها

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

## متغیرهای مشترک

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
