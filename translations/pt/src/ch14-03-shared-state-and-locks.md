# Estado compartilhado e locks

Duas goroutines que escrevem a mesma variável sem coordenação produzem uma data
race: o resultado depende do timing. Um `sync.Mutex` faz a seção de código
que toca o valor rodar para uma goroutine por vez:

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

Mantenha a seção travada curta: tudo dentro dela, incluindo um `println` lento, faz
outras goroutines esperarem.

Quando muitas goroutines leem e poucas escrevem, `sync.RwMutex` deixa leitores rodarem ao
mesmo tempo enquanto um escritor recebe acesso exclusivo:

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

`sync.Once` é o terceiro primitivo cotidiano: ele roda uma função exatamente uma vez,
mesmo quando várias goroutines o chamam:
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

`sync.arc` é o primitivo de posse compartilhada: um `Arc[T]` mantém um valor no heap
vivo enquanto vários donos mantêm clones dele, e o libera quando o último
é descartado. A contagem é atualizada atomicamente, então clones podem atravessar
fronteiras de goroutines:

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

Ele requer o modo de posse (`v -ownership run main.v`): com a posse rastreada,
o compilador sabe quando cada handle sai de escopo e o descarta. Um `Weak[T]`
(`shared.downgrade()`, depois `weak.upgrade()`) pode observar a alocação sem
mantê-la viva. O Capítulo 18 cobre o próprio modo de posse.

## Variáveis compartilhadas

V também tem um marcador `shared` no nível da linguagem. Uma variável shared só pode ser
tocada dentro de blocos `lock` (escrita) ou `rlock` (leitura), e o compilador impõe
isso:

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

Acessar `total` fora de um bloco de lock é um erro de compilação, não uma surpresa
em tempo de execução. O mesmo marcador funciona em campos de struct:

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
