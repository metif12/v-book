# Estado compartido y locks

Dos goroutines que escriben la misma variable sin coordinación producen una carrera de datos: el resultado depende del tiempo. Un `sync.Mutex` hace que la sección de código que toca el valor se ejecute para una goroutine a la vez:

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

Mantén corta la sección bloqueada: todo lo que hay dentro, incluido un `println` lento, hace esperar a las demás goroutines.

Cuando muchas goroutines leen y pocas escriben, `sync.RwMutex` permite a los lectores ejecutarse a la vez mientras un escritor obtiene acceso exclusivo:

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

`sync.Once` es la tercera primitiva cotidiana: ejecuta una función exactamente una vez, aunque varias goroutines la llamen:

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

`sync.arc` es la primitiva de propiedad compartida: un `Arc[T]` mantiene vivo un valor del heap mientras varios dueños tienen clones de él, y lo libera cuando se suelta el último. El contador se actualiza de forma atómica, así que los clones pueden cruzar límites de goroutine:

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

Requiere el modo de propiedad (`v -ownership run main.v`): con la propiedad rastreada, el compilador sabe cuándo cada handle sale de su ámbito y lo suelta. Un `Weak[T]` (`shared.downgrade()`, luego `weak.upgrade()`) puede observar la asignación sin mantenerla viva. El Capítulo 18 cubre el modo de propiedad en sí.

## Variables compartidas

V también tiene un marcador `shared` a nivel de lenguaje. Una variable shared solo se puede tocar dentro de bloques `lock` (escritura) o `rlock` (lectura), y el compilador lo impone:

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

Acceder a `total` fuera de un bloque lock es un error de compilación, no una sorpresa en tiempo de ejecución. El mismo marcador funciona en campos de struct:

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
