# Shared State and Locks

조정 없이 같은 변수에 쓰는 두 고루틴은 데이터 레이스를 만듭니다: 결과가 타이밍에 달려 있습니다. `sync.Mutex`는 그 값을 건드리는 코드 구간이 한 번에 한 고루틴씩만 실행되게 합니다:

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

잠근 구간은 짧게 유지하세요: 그 안의 모든 것, 느린 `println`까지도 다른 고루틴을 기다리게 합니다.

많이 읽고 적게 쓸 때는 `sync.RwMutex`가 읽기끼리는 동시에 실행되게 하면서 쓰기에는 독점 접근을 줍니다:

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

`sync.Once`는 세 번째 일상 프리미티브입니다: 여러 고루틴이 호출해도 함수를 정확히 한 번만 실행합니다:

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

`sync.arc`는 공유 소유권 프리미티브입니다: `Arc[T]`는 여러 소유자가 복제본을 들고 있는 동안 힙 값 하나를 살려 두고, 마지막 하나가 드롭될 때 해제합니다. 카운트는 아토믹하게 갱신되므로, 복제본이 고루틴 경계를 넘을 수 있습니다:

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

이것은 소유권 모드(`v -ownership run main.v`)를 필요로 합니다: 소유권이 추적되면 컴파일러는 각 핸들이 언제 스코프를 벗어나 드롭되는지 압니다. `Weak[T]`(`shared.downgrade()` 후 `weak.upgrade()`)는 할당을 살려 두지 않고도 관찰할 수 있습니다. Chapter 18에서 소유권 모드 자체를 다룹니다.

## 공유 변수

V에는 언어 수준의 `shared` 표시자도 있습니다. 공유 변수는 `lock`(쓰기) 또는 `rlock`(읽기) 블록 안에서만 다룰 수 있고, 컴파일러가 그것을 강제합니다:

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

잠금 블록 밖에서 `total`에 접근하는 것은 런타임 놀라움이 아니라 컴파일 에러입니다. 같은 표시자는 struct 필드에도 동작합니다:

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
