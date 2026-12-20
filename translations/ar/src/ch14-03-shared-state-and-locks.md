# الحالة المشتركة والأقفال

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

## المتغيرات المشتركة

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
