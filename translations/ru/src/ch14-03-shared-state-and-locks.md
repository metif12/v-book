# Общее состояние и блокировки

Две горутины, пишущие одну переменную без координации, создают гонку данных:
результат зависит от момента времени. `sync.Mutex` заставляет участок кода,
который трогает значение, выполняться для одной горутины за раз:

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

Держите заблокированный участок коротким: всё внутри него, включая медленный
`println`, заставляет другие горутины ждать.

Когда читают многие горутины, а пишут немногие, `sync.RwMutex` позволяет читателям работать
одновременно, пока писатель получает эксклюзивный доступ:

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

`sync.Once` - третий повседневный примитив: он выполняет функцию ровно один раз,
даже когда её вызывают несколько горутин:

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

`sync.arc` - примитив совместного владения: `Arc[T]` держит одно значение в куче
живым, пока несколько владельцев хранят его клоны, и освобождает его, когда
последний отброшен. Счётчик обновляется атомарно, поэтому клоны могут пересекать
границы горутин:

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

Для этого нужен режим владения (`v -ownership run main.v`): при отслеживании владения
компилятор знает, когда каждый дескриптор покидает область видимости, и освобождает его.
`Weak[T]` (`shared.downgrade()`, затем `weak.upgrade()`) может наблюдать за
выделением, не удерживая его живым. Глава 18 посвящена самому режиму владения.

## Общие переменные

В V есть и языковой маркер `shared`. Общую переменную можно трогать только
внутри блоков `lock` (запись) или `rlock` (чтение), и компилятор это
обеспечивает:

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

Обращение к `total` вне блока блокировки - ошибка компиляции, а не сюрприз во время выполнения.
Тот же маркер работает и у полей структур:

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
