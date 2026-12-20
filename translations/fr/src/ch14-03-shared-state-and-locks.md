# État partagé et verrous

Deux goroutines qui écrivent la même variable sans coordination produisent une course de données : le résultat dépend du timing. Un `sync.Mutex` fait que la section de code touchant la valeur s'exécute pour une goroutine à la fois :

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

Gardez la section verrouillée courte : tout ce qu'elle contient, y compris un `println` lent, fait attendre les autres goroutines.

Quand beaucoup de goroutines lisent et peu écrivent, `sync.RwMutex` laisse les lecteurs s'exécuter en même temps tandis qu'un écrivain obtient l'accès exclusif :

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

`sync.Once` est la troisième primitive du quotidien : elle exécute une fonction exactement une fois, même quand plusieurs goroutines l'appellent :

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

`sync.arc` est la primitive de propriété partagée : un `Arc[T]` garde une valeur du tas en vie pendant que plusieurs propriétaires en détiennent des clones, et la libère quand le dernier est abandonné. Le compteur est mis à jour atomiquement, donc les clones peuvent traverser les frontières entre goroutines :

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

Cela exige le mode propriété (`v -ownership run main.v`) : quand la propriété est suivie, le compilateur sait quand chaque détenteur quitte la portée et l'abandonne. Un `Weak[T]` (`shared.downgrade()`, puis `weak.upgrade()`) peut observer l'allocation sans la garder en vie. Le chapitre 18 couvre le mode propriété lui-même.

## Variables partagées

V a aussi un marqueur `shared` au niveau du langage. Une variable partagée ne peut être touchée que dans des blocs `lock` (écriture) ou `rlock` (lecture), et le compilateur l'impose :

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

Accéder à `total` hors d'un bloc de verrou est une erreur de compilation, pas une surprise à l'exécution. Le même marqueur fonctionne sur les champs de struct :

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
