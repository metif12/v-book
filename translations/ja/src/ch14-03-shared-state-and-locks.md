# Shared State and Locks

調整なしで同じ変数に書き込む2つのgoroutineはデータレースを生みます：結果はタイミング次第です。`sync.Mutex`は、その値に触れるコードの区間を一度に1つのgoroutineだけが実行するようにします：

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

ロックした区間は短く保ってください：その中のすべて - 遅い`println`も含めて - が他のgoroutineを待たせます。

多くのgoroutineが読み、少ししか書かないときは、`sync.RwMutex`が読み手を同時に走らせながら、書き手に排他的なアクセスを与えます：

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

`sync.Once`は3つ目の日常的なプリミティブです：複数のgoroutineが呼んでも、関数をちょうど1回だけ実行します：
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

`sync.arc`は共有所有権のプリミティブです：`Arc[T]`は複数の所有者がそのクローンを持つ間、1つのヒープ上の値を生かし続け、最後の1つがドロップされたときに解放します。カウントはアトミックに更新されるので、クローンはgoroutineの境界を越えられます：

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

これは所有権モード（`v -ownership run main.v`）を必要とします：所有権が追跡されると、コンパイラは各ハンドルがスコープを離れるときを知り、ドロップします。`Weak[T]`（`shared.downgrade()`、そして`weak.upgrade()`）はアロケーションを生かし続けずに観察できます。第18章が所有権モード自体を扱います。

## 共有変数

Vには言語レベルの`shared`の印もあります。共有変数は`lock`（書き込み）または`rlock`（読み取り）ブロックの中だけで触れ、コンパイラがそれを強制します：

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

ロックブロックの外で`total`にアクセスするのは、実行時の驚きではなくコンパイルエラーです。同じ印はstructのフィールドにも働きます：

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
