# Capítulo 14: Concurrencia

La mayoría de los programas pasan el tiempo esperando: a un disco, a una respuesta de red, o a un cálculo largo. La concurrencia permite al programa hacer otra cosa durante esa espera. V te da tres herramientas para eso:

- `go` inicia una función en segundo plano y se olvida de ella.
- `spawn` inicia una función en segundo plano y devuelve un handle sobre el que puedes esperar.
- Los canales y el módulo `sync` mueven valores entre las piezas en ejecución y protegen la memoria que comparten.

Este capítulo empieza con las formas simples y termina con los detalles que deciden si un programa concurrente es correcto o solo afortunado.

## Lo básico

### Iniciar trabajo con `go`

Pon `go` delante de una llamada a función y la llamada se ejecuta concurrentemente con el resto del programa:

```v
fn worker(id int) {
	println('worker ${id}')
}

fn main() {
	for i in 0 .. 3 {
		go worker(i)
	}
	println('main done')
}
```

`go` retorna inmediatamente. El orden de las líneas de arriba no es fijo, y el programa puede incluso terminar antes de que un worker imprima algo. Ese es el punto de una goroutine: es trabajo independiente, no una llamada a función con la que puedas contar.

Una llamada `go` descarta cualquier valor de retorno. Si necesitas el resultado, usa `spawn`.

### Unir una sola tarea con `spawn`

`spawn` también inicia la función, pero devuelve un handle de hilo. Llamar `wait()` sobre el handle bloquea hasta que la función termina y te da su valor de retorno:

```v
fn square(n int) int {
	return n * n
}

fn main() {
	t := spawn square(6)
	println(t.wait())
}
```
```output
36
```

`wait()` solo se puede llamar una vez por handle (una segunda llamada falla en tiempo de ejecución), y es lo que convierte una tarea en segundo plano en una tarea unida. Una closure también funciona:

```v
fn main() {
	t := spawn fn () int {
		return 6 * 7
	}()
	println(t.wait())
}
```
```output
42
```

### Esperar a un grupo con `sync.WaitGroup`

Cuando varias goroutines deben terminar todas antes de que el programa continúe, usa un `sync.WaitGroup`. Añade uno al contador antes de iniciar cada tarea, márcala como hecha cuando la tarea termina, y espera a que el contador llegue a cero:

```v
import sync

fn worker(id int, mut wg sync.WaitGroup) {
	defer {
		wg.done()
	}
	println('worker ${id} done')
}

fn main() {
	mut wg := sync.new_waitgroup()
	for i in 0 .. 3 {
		wg.add(1)
		go worker(i, mut wg)
	}
	wg.wait()
	println('all workers finished')
}
```

El `defer` garantiza `done()` incluso si el worker retorna antes de tiempo con un `return`. Llamar `add` después de que `wait` haya empezado es un bug: la espera puede retornar mientras la nueva tarea sigue ejecutándose.

### Canales

Un canal es una tubería tipada entre goroutines. El envío usa `<-` a la izquierda, la recepción lo usa a la derecha:

```v
fn main() {
	ch := chan int{cap: 2}
	ch <- 1
	ch <- 2
	println(<-ch)
	println(<-ch)
}
```
```output
1
2
```

`chan int{}` no tiene buffer: un envío bloquea hasta que alguien recibe. `chan int{cap: 2}` tiene sitio para dos valores, así que los envíos de arriba no bloquean. Esta es la forma clásica de entregar trabajo a otra goroutine:

```v
fn main() {
	ch := chan int{}
	go fn (ch chan int) {
		ch <- 42
	}(ch)
	println(<-ch)
}
```

La goroutine principal bloquea en `<-ch` hasta que el emisor pone 42.

### Cerrar un canal

`close()` dice que no se enviarán más valores. Una recepción de un canal cerrado devuelve el valor cero del elemento, y la rama `or` te dice que el canal se cerró en lugar de llegar un valor real:

```v
fn main() {
	ch := chan int{cap: 2}
	ch <- 1
	ch <- 2
	ch.close()
	for {
		x := <-ch or { break }
		println(x)
	}
	println('channel closed')
}
```
```output
1
2
channel closed
```

Este patrón `for` + `or { break }` es la forma de drenar un canal en V: no hay forma `for x in ch`.

### Envíos y recepciones no bloqueantes

`try_push` y `try_pop` nunca bloquean. Devuelven un enum: `.success` cuando la operación ocurrió, `.not_ready` cuando el canal no podía aceptar o suministrar un valor en ese momento:

```v
fn main() {
	ch := chan int{cap: 1}
	println(ch.try_push(7))
	println(ch.try_push(8))
	mut out := 0
	println(ch.try_pop(mut out))
	println(out)
}
```
```output
success
not_ready
success
7
```

### Proteger estado compartido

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

### Variables compartidas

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

### Atómicos

Para un entero o un puntero, un lock es más pesado de lo necesario. `sync.stdatomic` proporciona operaciones atómicas que son seguras entre goroutines:

```v
import sync.stdatomic

fn main() {
	mut counter := stdatomic.new_atomic(u64(0))
	counter.add(1)
	counter.add(1)
	println(counter.load())
	println(counter.compare_and_swap(2, 10))
	println(counter.load())
}
```
```output
2
true
10
```

### `select`

`select` espera a varias operaciones de canal a la vez y ejecuta la rama que esté lista primero. Una rama de timeout se escribe como una duración:

```v
import time

fn main() {
	ch := chan int{}
	select {
		x := <-ch {
			println('got ${x}')
		}
		50 * time.millisecond {
			println('timeout')
		}
	}
}
```
```output
timeout
```

`select` también puede enviar, y una rama `else` se ejecuta cuando nada está listo:

```v
fn main() {
	a := chan int{cap: 1}
	b := chan string{}
	select {
		a <- 42 {
			println('sent ${<-a}')
		}
		x := <-b {
			println('got ${x}')
		}
		else {
			println('nothing ready')
		}
	}
}
```
```output
sent 42
```

## Profundizando

### Qué hace realmente cerrar un canal

Después de `close()`, las recepciones siguen teniendo éxito con el valor cero hasta que el buffer está vacío, luego devuelven inmediatamente el valor cero. La rama `or` es como detectas eso:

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

Enviar a un canal cerrado es un pánico en tiempo de ejecución (`V panic: push on closed channel`). Cuando un emisor puede competir con un cerrador, usa la forma `or` del envío:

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

`ch.closed` es una propiedad legible, y `ch.len` informa cuántos valores hay en el buffer.

`close()` también puede llevar un error. Los receptores lo ven en la rama `or`, lo que convierte un canal en una forma de informar por qué paró un productor:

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

### Reglas de canales que vale la pena conocer

Los canales de V son bidireccionales. No hay tipos de canal solo-envío o solo-recepción, así que esto no compila:

```v ignore
fn sender(ch chan<- int) {
	ch <- 42
}

fn receiver(ch <-chan int) {
	println(<-ch)
}
```

Un canal tampoco es iterable. Esto es un error de compilación:

```v ignore
fn main() {
	ch := chan int{}
	for x in ch {
		println(x)
	}
}
```

Usa `for { x := <-ch or { break } }` en su lugar. Los canales pueden llevar structs e incluso valores de función:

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

### Las closures capturan explícitamente

Una closure debe listar entre corchetes cada variable externa que usa. El compilador rechaza una captura implícita:

```v ignore
fn main() {
	msg := 'hello'
	f := fn () {
		println(msg) // error: `msg` must be explicitly listed as inherited variable
	}
	f()
}
```

La solución es `fn [msg] () {`. Dentro de un bucle, captura la variable del bucle para obtener una copia por iteración:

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

Capturar `i` en la lista da a cada closure su propia copia, así que las tres funciones imprimen `0 1 2`.

### `go`, `spawn` y receptores de métodos

`go` y `spawn` funcionan con funciones y con métodos, pero un método con receptor `mut` por valor no se puede iniciar así:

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

Usa un receptor de referencia (`fn (c &Counter) read()`) o pasa los datos explícitamente. Una llamada `go` también descarta un valor de retorno en silencio; `spawn` es la forma que lo conserva:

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

### El proceso termina con `main`

Cuando `main` retorna, el proceso sale, aunque haya goroutines todavía ejecutándose:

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

Por eso importa `WaitGroup.wait()` o `handle.wait()`: sin una unión, una tarea en segundo plano puede morir a mitad de su trabajo.

### Pool de workers

Los canales y un WaitGroup se combinan en el pool de workers estándar: los productores envían trabajos, los workers los consumen, y cerrar el canal de trabajos termina a los workers.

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

La suma siempre es 55 (`1 + 4 + 9 + 16 + 25`), pero qué worker calcula cada cuadrado no es fijo.

### Variables shared y closures

Una variable `shared` no se puede capturar en una closure y bloquear allí: la captura la copia, y la copia ya no es shared. El compilador dice `` `counter` must be declared as `shared` variable to be locked ``. Pasa los datos shared a una función declarada con un parámetro `shared`, o usa un struct protegido por mutex para trabajo entre goroutines.

### El módulo `goroutines`

La biblioteca estándar también incluye un módulo `goroutines`, marcado como experimental en su README. Describe un planificador GMP estilo Go (goroutines multiplexadas sobre hilos del SO), e `import goroutines` compila junto a la sintaxis `go` ordinaria. Como es experimental, las formas `go` y `spawn` mostradas en este capítulo son con las que debes contar.

### Encontrar carreras

En plataformas soportadas, compila con `-race` para ejecutar bajo ThreadSanitizer:

```bash
v -race run main.v
```

Las compilaciones con race informan accesos en conflicto con stack traces. Son más lentas y usan más memoria, y no están disponibles en todos los objetivos - `v -race` en Windows informa la lista de plataformas soportadas. Úsalas en CI, no como tu compilación por defecto.

## Errores comunes

| Error | Qué pasa | Solución |
|---|---|---|
| Esperar que `main` espere a `go` | El proceso puede salir antes de que la goroutine se ejecute | Usa `sync.WaitGroup` o `spawn(...).wait()` |
| Tocar datos compartidos sin lock | Una carrera de datos: los resultados dependen del tiempo | `sync.Mutex`, o `shared` + `lock`/`rlock` |
| Capturar una variable en una closure implícitamente | Error de compilación: must be explicitly listed as inherited variable | Escribe `fn [x] () {` |
| `go c.inc()` sobre un receptor `mut` por valor | Error de compilación: non-reference mutable receiver | Usa un receptor `&T` o pasa valores |
| `for x in ch` | Error de compilación: cannot index `chan T` | `for { x := <-ch or { break } }` |
| `chan<- int` / `<-chan int` | Error de compilación: los canales son bidireccionales | Usa `chan T` simple |
| Enviar a un canal cerrado sin `or` | Pánico en tiempo de ejecución: push on closed channel | `ch <- v or { ... }` |
| Bloquear una variable `shared` copiada | Error de compilación: la copia de la closure no es shared | Pásala como parámetro `shared` o usa un mutex |

## Referencia

| Operación | Significado |
|---|---|
| `go f()` | Inicia `f` concurrentemente, descarta su resultado |
| `t := spawn f()` | Inicia `f`, conserva un handle |
| `t.wait()` | Bloquea hasta terminar, devuelve el resultado |
| `ch := chan T{}` | Canal sin buffer |
| `ch := chan T{cap: n}` | Canal con buffer para `n` valores |
| `ch <- v` | Envía (bloquea si está lleno o no hay buffer) |
| `x := <-ch` | Recibe (bloquea si está vacío) |
| `x := <-ch or { ... }` | Recibe, con una rama para un canal cerrado |
| `ch <- v or { ... }` | Envía, con una rama para un canal cerrado |
| `ch.close()` | No más envíos |
| `ch.closed` / `ch.len` | Bandera de cerrado / valores en buffer |
| `ch.try_push(v)` / `ch.try_pop(mut x)` | No bloqueante, devuelve `.success` o `.not_ready` |
| `select { ... }` | Gana la primera operación de canal lista |
| `lock x { ... }` / `rlock x { ... }` | Acceso exclusivo / compartido a una variable `shared` |

| Elemento de `sync` | Uso |
|---|---|
| `sync.WaitGroup` | Esperar a un grupo de tareas |
| `sync.Mutex` | Un escritor a la vez |
| `sync.RwMutex` | Muchos lectores o un escritor |
| `sync.Once` | Ejecutar una función exactamente una vez |
| `sync.stdatomic` | Operaciones sin lock para enteros y punteros |

## Ejercicios

1. Inicia tres goroutines que impriman cada una su id, únelas con un `WaitGroup`, e imprime `done` después.
2. Construye un pipeline de canales: una goroutine envía los números 1 a 10, una segunda los eleva al cuadrado, y la goroutine principal suma los resultados.
3. Escribe un `Counter` con un `sync.Mutex`, ejecuta 10 goroutines que sumen 1 mil veces cada una, y comprueba que el valor final es 10000. Luego quita el lock y mira si el resultado sigue siendo 10000.

## Siguiente

[Capítulo 15: Framework Web Veb](ch15-veb-web-framework.md)
