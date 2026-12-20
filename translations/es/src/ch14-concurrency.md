# Capítulo 14: Concurrencia

La mayoría de los programas pasan el tiempo esperando: a un disco, a una respuesta de red, o a un cálculo largo. La concurrencia permite al programa hacer otra cosa durante esa espera. V te da tres herramientas para eso:

- `go` inicia una función en segundo plano y se olvida de ella.
- `spawn` inicia una función en segundo plano y devuelve un handle sobre el que puedes esperar.
- Los canales y el módulo `sync` mueven valores entre las piezas en ejecución y protegen la memoria que comparten.

Este capítulo empieza con las formas simples y termina con los detalles que deciden si un programa concurrente es correcto o solo afortunado.


## En este capítulo

- [Iniciar tareas](ch14-01-starting-tasks.md)
- [Canales](ch14-02-channels.md)
- [Estado compartido y locks](ch14-03-shared-state-and-locks.md)
- [Atómicos y select](ch14-04-atomics-and-select.md)
- [Concurrencia estructurada](ch14-05-structured-concurrency.md)
- [Concurrencia](ch14-06-by-example-concurrency.md)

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

[Capítulo 15: Interoperabilidad con C](ch15-c-interop.md)
